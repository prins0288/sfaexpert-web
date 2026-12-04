package in.opt.sfa.tenant.transfer;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.security.Authz;
import in.opt.sfa.security.UserContext;
import in.opt.sfa.tenant.transfer.TransferRules.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Moves or copies the clients, retailers, parties (client_master) and areas (area_master) of one employee to another, and changes the state of an employee with or without his data.
 * Every action is one row in data_transfer_batch (who did it, from whom to whom, what was chosen) with every change in data_transfer_item (old and new values), so it can be rolled back.
 */
@Service
public class DataTransferService {
    private static final ObjectMapper JSON = new ObjectMapper();
    private final JdbcTemplate jdbc;

    public DataTransferService(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }
    private static Long l(Object o) { return s(o) == null ? null : Long.valueOf(s(o)); }
    private static boolean b(Object o) { return o instanceof Boolean x ? x : o != null && ("true".equalsIgnoreCase(o.toString()) || "1".equals(o.toString())); }
    private static String me() { return UserContext.get() == null ? null : UserContext.get().empId(); }
    private void admin() { Authz.requireRole("ADMIN"); try { jdbc.queryForObject("SELECT COUNT(*) FROM data_transfer_batch WHERE 1 = 0", Integer.class); } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("The transfer tables are missing - run migration 147_data_transfer.sql"); } }
    private static String json(Object o) { try { return JSON.writeValueAsString(o); } catch (Exception e) { return null; } }
    private static Map<String, Object> map(String j) { try { return j == null ? new HashMap<>() : JSON.readValue(j, new TypeReference<Map<String, Object>>() { }); } catch (Exception e) { return new HashMap<>(); } }
    private static Set<Long> ids(Object o) { Set<Long> r = new LinkedHashSet<>(); if (o instanceof List<?> x) for (Object v : x) if (s(v) != null) r.add(Long.valueOf(s(v))); return r; }

    // ------------------------------------------------------------------ pickers
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> employees() {
        admin();
        return jdbc.queryForList("SELECT e.emp_id AS id, e.emp_code AS code, e.emp_name AS name, CONCAT(e.emp_name, ' (', e.emp_code, ')') AS label, e.is_active AS active, e.state_id AS stateId, e.hq_id AS hqId, st.state_name AS state, hq.hq_name AS hq, "
                + "(SELECT COUNT(*) FROM client_master c WHERE c.mapped_emp_code = e.emp_id) AS clients, (SELECT COUNT(*) FROM area_master a WHERE a.emp_id = e.emp_id) AS areas FROM emp_detail e LEFT JOIN state_master st ON st.oid = e.state_id LEFT JOIN hq_master hq ON hq.oid = e.hq_id WHERE COALESCE(e.is_vacant, 0) = 0 ORDER BY e.emp_name");
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> states() {
        admin(); Map<String, Object> m = new LinkedHashMap<>();
        m.put("states", jdbc.queryForList("SELECT oid AS id, state_name AS name FROM state_master ORDER BY state_name")); m.put("hqs", jdbc.queryForList("SELECT oid AS id, hq_name AS name, state_oid AS stateId FROM hq_master WHERE is_active = 1 ORDER BY hq_name")); return m;
    }

    /** What the from-employee has: client types with counts, areas with the clients in them, clients without an area. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> options(String empId) {
        admin(); Map<String, Object> o = new LinkedHashMap<>();
        o.put("types", jdbc.queryForList("SELECT t.oid AS id, t.type_name AS name, COUNT(c.id) AS total, COALESCE(SUM(c.is_active), 0) AS active FROM client_type t LEFT JOIN client_master c ON c.client_type_id = t.oid AND c.mapped_emp_code = ? WHERE t.is_active = 1 GROUP BY t.oid, t.type_name ORDER BY t.type_name", empId));
        List<Map<String, Object>> areas = jdbc.queryForList("SELECT a.id, a.area_code AS code, a.area_name AS name, a.is_home AS home, a.emp_id AS owner, (SELECT COUNT(*) FROM client_master c WHERE c.city_id = a.id AND c.mapped_emp_code = ?) AS clients, (SELECT COUNT(*) FROM client_master c WHERE c.city_id = a.id AND c.mapped_emp_code = ? AND c.is_active = 1) AS activeClients "
                + "FROM area_master a WHERE a.emp_id = ? OR a.id IN (SELECT c.city_id FROM client_master c WHERE c.mapped_emp_code = ? AND c.city_id IS NOT NULL) ORDER BY a.area_name", empId, empId, empId, empId);
        for (Map<String, Object> a : areas) a.put("byType", jdbc.queryForList("SELECT t.type_name AS name, COUNT(*) AS n FROM client_master c JOIN client_type t ON t.oid = c.client_type_id WHERE c.city_id = ? AND c.mapped_emp_code = ? GROUP BY t.type_name", a.get("id"), empId));
        o.put("areas", areas); o.put("noArea", jdbc.queryForObject("SELECT COUNT(*) FROM client_master WHERE mapped_emp_code = ? AND city_id IS NULL", Integer.class, empId));
        return o;
    }

    // ------------------------------------------------------------------ helpers
    private Map<String, Object> emp(String id) {
        if (id == null) throw new IllegalArgumentException("Choose the employee");
        return jdbc.queryForList("SELECT emp_id, emp_code, emp_name, state_id, hq_id, division_id, designation, manager_id, is_active FROM emp_detail WHERE emp_id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Employee not found"));
    }
    private static String label(Map<String, Object> e) { return e.get("emp_name") + " (" + e.get("emp_code") + ")"; }
    private String actorName() { String m = me(); if (m == null) return null; return jdbc.queryForList("SELECT emp_name FROM emp_detail WHERE emp_id = ?", String.class, m).stream().findFirst().orElse(null); }

    private record Ctx(Map<String, Object> from, Map<String, Object> to, Plan plan, List<Cl> mine, Map<Long, Ar> areas) { }

    private Ctx context(Map<String, Object> b, String mode) {
        Map<String, Object> from = emp(s(b.get("fromEmp"))), to = emp(s(b.get("toEmp")));
        if (from.get("emp_id").equals(to.get("emp_id"))) throw new IllegalArgumentException("The from and the to employee must be different");
        String fromId = (String) from.get("emp_id");
        List<Cl> mine = new ArrayList<>(); for (Map<String, Object> r : jdbc.queryForList("SELECT id, city_id, is_active, client_type_id FROM client_master WHERE mapped_emp_code = ?", fromId))
            mine.add(new Cl(((Number) r.get("id")).longValue(), r.get("city_id") == null ? null : ((Number) r.get("city_id")).longValue(), b(r.get("is_active")), r.get("client_type_id") == null ? 0 : ((Number) r.get("client_type_id")).longValue()));
        Set<Long> areaIds = new HashSet<>(); mine.forEach(c -> { if (c.areaId() != null) areaIds.add(c.areaId()); });
        Map<Long, Ar> areas = new HashMap<>();
        for (Map<String, Object> r : jdbc.queryForList("SELECT id, emp_id, is_home FROM area_master WHERE emp_id = ?" + (areaIds.isEmpty() ? "" : " OR id IN (" + areaIds.stream().map(String::valueOf).collect(Collectors.joining(",")) + ")"), fromId))
            areas.put(((Number) r.get("id")).longValue(), new Ar(((Number) r.get("id")).longValue(), (String) r.get("emp_id"), b(r.get("is_home"))));
        Map<Long, Integer> others = new HashMap<>(); for (Map<String, Object> r : jdbc.queryForList("SELECT city_id, COUNT(*) AS n FROM client_master WHERE city_id IS NOT NULL AND is_active = 1 AND (mapped_emp_code IS NULL OR mapped_emp_code <> ?) GROUP BY city_id", fromId)) others.put(((Number) r.get("city_id")).longValue(), ((Number) r.get("n")).intValue());
        boolean allAreas = b(b.get("allAreas")); Set<Long> scope = allAreas ? null : ids(b.get("areaIds"));
        Plan p = TransferRules.plan(mode, fromId, mine, others, areas, ids(b.get("types")), scope, !b.containsKey("includeNoArea") || b(b.get("includeNoArea")), b(b.get("includeInactive")));
        return new Ctx(from, to, p, mine, areas);
    }

    private Long sameNameArea(String empId, String name) {
        return jdbc.queryForList("SELECT id FROM area_master WHERE emp_id = ? AND LOWER(TRIM(area_name)) = LOWER(TRIM(?)) AND is_home = 0 ORDER BY status DESC, id LIMIT 1", Long.class, empId, name).stream().findFirst().orElse(null);
    }

    /** What would happen - nothing is changed. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> preview(Map<String, Object> b) {
        admin(); String mode = mode(b); if ("STATE".equals(mode)) return statePreview(b);
        Ctx c = context(b, mode); String toId = (String) c.to().get("emp_id"); Map<String, Object> o = new LinkedHashMap<>();
        List<Map<String, Object>> areaRows = new ArrayList<>(); int moved = 0, created = 0, reused = 0;
        for (Map.Entry<Long, Act> e : c.plan().areas().entrySet()) {
            Map<String, Object> a = jdbc.queryForMap("SELECT area_code, area_name FROM area_master WHERE id = ?", e.getKey()); Map<String, Object> r = new LinkedHashMap<>(); r.put("name", a.get("area_name")); r.put("code", a.get("area_code"));
            int n = (int) c.mine().stream().filter(x -> e.getKey().equals(x.areaId()) && (c.plan().selected().contains(x.id()) || c.plan().followers().contains(x.id()))).count(); r.put("clients", n);
            String what = switch (e.getValue()) { case MOVE -> "MOVE"; case HOME -> "HOME"; default -> sameNameArea(toId, (String) a.get("area_name")) != null ? "REUSE" : "CREATE"; }; r.put("action", what);
            if ("MOVE".equals(what)) moved++; else if ("CREATE".equals(what)) created++; else if ("REUSE".equals(what)) reused++; areaRows.add(r);
        }
        int dup = 0; if ("COPY".equals(mode)) for (Long id : c.plan().selected()) if (alreadyThere(id, toId)) dup++;
        Map<String, Integer> byType = new LinkedHashMap<>(); for (Map<String, Object> r : jdbc.queryForList("SELECT t.type_name AS n, COUNT(*) AS k FROM client_master c JOIN client_type t ON t.oid = c.client_type_id WHERE c.id IN (" + inList(c.plan().selected(), c.plan().followers()) + ") GROUP BY t.type_name")) byType.put((String) r.get("n"), ((Number) r.get("k")).intValue());
        o.put("mode", mode); o.put("from", label(c.from())); o.put("to", label(c.to())); o.put("clients", c.plan().selected().size() + c.plan().followers().size()); o.put("followers", c.plan().followers().size()); o.put("byType", byType);
        o.put("areas", areaRows); o.put("areasMoved", moved); o.put("areasCreated", created); o.put("areasReused", reused); o.put("alreadyThere", dup);
        o.put("stateChange", c.to().get("state_id") != null); o.put("toState", c.to().get("state_id"));
        return o;
    }
    private static String inList(Set<Long> a, Set<Long> bb) { Set<Long> all = new LinkedHashSet<>(a); all.addAll(bb); return all.isEmpty() ? "-1" : all.stream().map(String::valueOf).collect(Collectors.joining(",")); }

    private boolean alreadyThere(long clientId, String toId) {
        return jdbc.queryForObject("SELECT COUNT(*) FROM client_master n JOIN client_master o ON o.id = ? WHERE n.mapped_emp_code = ? AND n.client_type_id <=> o.client_type_id AND n.client_name = o.client_name AND n.mobile_number_1 <=> o.mobile_number_1", Integer.class, clientId, toId) > 0;
    }

    private static String mode(Map<String, Object> b) { String m = String.valueOf(b.getOrDefault("mode", "TRANSFER")).toUpperCase(); if (!List.of("TRANSFER", "COPY", "STATE").contains(m)) throw new IllegalArgumentException("Choose Transfer, Copy or State change"); return m; }

    private long batch(String mode, Map<String, Object> from, Map<String, Object> to, Map<String, Object> options, String note) {
        String user = UserContext.get() == null ? null : UserContext.get().username();
        jdbc.update("INSERT INTO data_transfer_batch (mode, from_emp, from_name, to_emp, to_name, options_json, note, done_by, done_by_user, done_by_name) VALUES (?,?,?,?,?,?,?,?,?,?)", mode, from.get("emp_id"), label(from), to == null ? null : to.get("emp_id"), to == null ? null : label(to), json(options), note, me(), user, actorName());
        return jdbc.queryForObject("SELECT LAST_INSERT_ID()", Long.class);
    }
    private void item(long batch, String entity, Long id, String code, String name, String extra, String action, Object oldV, Object newV, String note) {
        jdbc.update("INSERT INTO data_transfer_item (batch_id, entity, entity_id, entity_code, entity_name, extra, action, old_json, new_json, note) VALUES (?,?,?,?,?,?,?,?,?,?)", batch, entity, id, code, name, extra, action, oldV == null ? null : json(oldV), newV == null ? null : json(newV), note);
    }

    // ------------------------------------------------------------------ transfer / copy
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> execute(Map<String, Object> b) {
        admin(); String mode = mode(b); if ("STATE".equals(mode)) return stateExecute(b);
        Ctx c = context(b, mode); String fromId = (String) c.from().get("emp_id"), toId = (String) c.to().get("emp_id"); String note = s(b.get("note")); if (note != null && note.length() > 300) throw new IllegalArgumentException("Note is too long (300 characters)");
        if (c.plan().selected().isEmpty() && c.plan().areas().isEmpty()) throw new IllegalArgumentException("Nothing is selected to " + mode.toLowerCase());
        Long toState = c.to().get("state_id") == null ? null : ((Number) c.to().get("state_id")).longValue(), toHq = c.to().get("hq_id") == null ? null : ((Number) c.to().get("hq_id")).longValue();
        Map<String, Object> opts = new LinkedHashMap<>(); for (String k : List.of("types", "areaIds", "allAreas", "includeNoArea", "includeInactive")) opts.put(k, b.get(k));
        long batch = batch(mode, c.from(), c.to(), opts, note); int clientsN = 0, moved = 0, created = 0;
        Map<Long, Long> areaMap = new HashMap<>();   // area of the from-employee -> area the clients go into
        for (Map.Entry<Long, Act> e : c.plan().areas().entrySet()) {
            Map<String, Object> a = jdbc.queryForMap("SELECT * FROM area_master WHERE id = ?", e.getKey()); String nm = (String) a.get("area_name"), code = (String) a.get("area_code");
            switch (e.getValue()) {
                case MOVE -> {
                    Map<String, Object> old = new LinkedHashMap<>(); old.put("emp_id", a.get("emp_id")); old.put("state_id", a.get("state_id")); old.put("hq_id", a.get("hq_id"));
                    Map<String, Object> nw = new LinkedHashMap<>(); nw.put("emp_id", toId); nw.put("state_id", toState != null ? toState : a.get("state_id")); nw.put("hq_id", toHq != null ? toHq : a.get("hq_id"));
                    jdbc.update("UPDATE area_master SET emp_id = ?, state_id = ?, hq_id = ?, updated_by = ? WHERE id = ?", toId, nw.get("state_id"), nw.get("hq_id"), me(), e.getKey()); item(batch, "AREA", e.getKey(), code, nm, null, "MOVED", old, nw, "all clients of the area went with it"); areaMap.put(e.getKey(), e.getKey()); moved++;
                }
                case HOME -> { Long home = jdbc.queryForList("SELECT id FROM area_master WHERE emp_id = ? AND is_home = 1 LIMIT 1", Long.class, toId).stream().findFirst().orElse(null); areaMap.put(e.getKey(), home); }
                case CLONE -> {
                    Long ex = sameNameArea(toId, nm);
                    if (ex != null) { areaMap.put(e.getKey(), ex); item(batch, "AREA", ex, null, nm, null, "REUSED", null, null, "the employee already had an area of this name"); }
                    else { long nid = cloneArea(e.getKey(), toId, toState, toHq, code); areaMap.put(e.getKey(), nid); item(batch, "AREA", nid, jdbc.queryForObject("SELECT area_code FROM area_master WHERE id = ?", String.class, nid), nm, null, "CREATED", null, Map.of("copy_of", e.getKey()), "new area of the same name"); created++; }
                }
            }
        }
        Set<Long> all = new LinkedHashSet<>(c.plan().selected()); all.addAll(c.plan().followers()); int skipped = 0;
        for (Long id : all) {
            Map<String, Object> cl = jdbc.queryForMap("SELECT id, client_code, client_name, client_type_id, mapped_emp_code, state_id, district_id, city_id FROM client_master WHERE id = ?", id);
            String type = jdbc.queryForList("SELECT type_name FROM client_type WHERE oid = ?", String.class, cl.get("client_type_id")).stream().findFirst().orElse(null);
            Long oldArea = cl.get("city_id") == null ? null : ((Number) cl.get("city_id")).longValue(); Long newArea = oldArea == null ? null : areaMap.getOrDefault(oldArea, oldArea);
            Long oldState = cl.get("state_id") == null ? null : ((Number) cl.get("state_id")).longValue(); Long newState = toState != null ? toState : oldState; Object newDistrict = Objects.equals(oldState, newState) ? cl.get("district_id") : null;
            if ("COPY".equals(mode)) {
                if (alreadyThere(id, toId)) { item(batch, "CLIENT", id, (String) cl.get("client_code"), (String) cl.get("client_name"), type, "UPDATED", null, null, "skipped: the employee already has this client"); jdbc.update("UPDATE data_transfer_item SET status = 'SKIPPED' WHERE batch_id = ? AND entity = 'CLIENT' AND entity_id = ?", batch, id); skipped++; continue; }
                long nid = cloneClient(id, toId, newState, newDistrict, newArea, (String) cl.get("client_code"), cl.get("client_type_id")); clientsN++;
                item(batch, "CLIENT", nid, jdbc.queryForObject("SELECT client_code FROM client_master WHERE id = ?", String.class, nid), (String) cl.get("client_name"), type, "CREATED", null, Map.of("copy_of", id, "mapped_emp_code", toId, "state_id", newState == null ? "" : newState, "city_id", newArea == null ? "" : newArea), null);
            } else {
                Map<String, Object> old = new LinkedHashMap<>(); old.put("mapped_emp_code", cl.get("mapped_emp_code")); old.put("state_id", oldState); old.put("district_id", cl.get("district_id")); old.put("city_id", oldArea);
                Map<String, Object> nw = new LinkedHashMap<>(); nw.put("mapped_emp_code", toId); nw.put("state_id", newState); nw.put("district_id", newDistrict); nw.put("city_id", newArea);
                jdbc.update("UPDATE client_master SET mapped_emp_code = ?, state_id = ?, district_id = ?, city_id = ?, updated_by = ? WHERE id = ?", toId, newState, newDistrict, newArea, me(), id);
                item(batch, "CLIENT", id, (String) cl.get("client_code"), (String) cl.get("client_name"), type, "MOVED", old, nw, c.plan().followers().contains(id) ? "followed its area" : null); clientsN++;
            }
        }
        if (clientsN == 0 && moved == 0 && created == 0) throw new IllegalStateException("Nothing was " + ("COPY".equals(mode) ? "copied: the employee already has all these clients" : "changed"));   // the whole action is undone (one transaction): no empty record is kept
        jdbc.update("UPDATE data_transfer_batch SET clients_n = ?, areas_moved_n = ?, areas_created_n = ? WHERE id = ?", clientsN, moved, created, batch);
        Map<String, Object> r = new LinkedHashMap<>(); r.put("batchId", batch); r.put("clients", clientsN); r.put("areasMoved", moved); r.put("areasCreated", created); r.put("skipped", skipped); return r;
    }

    /** Copies a row of a table into a new row: every column the same, except the ones given (and the id / timestamps, which the database fills). */
    private long cloneRow(String table, String idCol, long id, Map<String, Object> overrides, Set<String> skip) {
        List<String> cols = jdbc.queryForList("SELECT column_name FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = ? ORDER BY ordinal_position", String.class, table);
        List<String> use = new ArrayList<>(); List<Object> args = new ArrayList<>(); StringBuilder sel = new StringBuilder();
        for (String c : cols) {
            if (c.equals(idCol) || c.equals("created_on") || c.equals("updated_on") || skip.contains(c)) continue;
            use.add("`" + c + "`"); if (sel.length() > 0) sel.append(", ");
            if (overrides.containsKey(c)) { sel.append("?"); args.add(overrides.get(c)); } else sel.append("`" + c + "`");
        }
        args.add(id); jdbc.update("INSERT INTO " + table + " (" + String.join(", ", use) + ") SELECT " + sel + " FROM " + table + " WHERE " + idCol + " = ?", args.toArray());
        return jdbc.queryForObject("SELECT LAST_INSERT_ID()", Long.class);
    }

    private long cloneArea(long areaId, String toId, Long state, Long hq, String code) {
        String base = code + "-" + jdbc.queryForObject("SELECT emp_code FROM emp_detail WHERE emp_id = ?", String.class, toId), cand = base.length() > 40 ? base.substring(base.length() - 40) : base; int n = 1;
        while (jdbc.queryForObject("SELECT COUNT(*) FROM area_master WHERE area_code = ?", Integer.class, cand) > 0) { String suf = "-" + (++n); cand = (base.length() + suf.length() > 40 ? base.substring(0, 40 - suf.length()) : base) + suf; }
        Map<String, Object> ov = new LinkedHashMap<>(); ov.put("area_code", cand); ov.put("emp_id", toId); ov.put("is_home", 0); ov.put("created_by", me()); ov.put("updated_by", me());
        Map<String, Object> a = jdbc.queryForMap("SELECT state_id, hq_id FROM area_master WHERE id = ?", areaId); ov.put("state_id", state != null ? state : a.get("state_id")); ov.put("hq_id", hq != null ? hq : a.get("hq_id"));
        return cloneRow("area_master", "id", areaId, ov, Set.of("home_emp_key"));
    }

    private long cloneClient(long id, String toId, Long state, Object district, Long area, String code, Object typeId) {
        String prefix = jdbc.queryForList("SELECT type_code FROM client_type WHERE oid = ?", String.class, typeId).stream().findFirst().map(x -> x.toUpperCase(Locale.ROOT).replaceAll("[^A-Z0-9]", "")).filter(x -> x.length() >= 2).map(x -> x.substring(0, 2)).orElse("CL");
        Long max = jdbc.queryForObject("SELECT MAX(CAST(SUBSTRING(client_code, ?) AS UNSIGNED)) FROM client_master WHERE client_code REGEXP ?", Long.class, prefix.length() + 1, "^" + prefix + "[0-9]+$");
        String nc = prefix + String.format("%05d", (max == null ? 0 : max) + 1);
        Map<String, Object> ov = new LinkedHashMap<>(); ov.put("client_code", nc); ov.put("mapped_emp_code", toId); ov.put("state_id", state); ov.put("district_id", district); ov.put("city_id", area); ov.put("created_by", me()); ov.put("updated_by", me());
        return cloneRow("client_master", "id", id, ov, Set.of());
    }

    // ------------------------------------------------------------------ state change of one employee
    private Map<String, Object> stateTarget(Map<String, Object> b) {
        Map<String, Object> e = emp(s(b.get("fromEmp"))); Long st = l(b.get("stateId")), hq = l(b.get("hqId")); if (st == null) throw new IllegalArgumentException("Choose the new state");
        if (jdbc.queryForObject("SELECT COUNT(*) FROM state_master WHERE oid = ?", Integer.class, st) == 0) throw new IllegalArgumentException("State not found");
        if (hq != null && jdbc.queryForObject("SELECT COUNT(*) FROM hq_master WHERE oid = ? AND state_oid = ?", Integer.class, hq, st) == 0) throw new IllegalArgumentException("This HQ does not belong to the chosen state");
        Map<String, Object> t = new LinkedHashMap<>(); t.put("emp", e); t.put("state", st); t.put("hq", hq); return t;
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> statePreview(Map<String, Object> b) {
        Map<String, Object> t = stateTarget(b); Map<String, Object> e = (Map<String, Object>) t.get("emp"); String id = (String) e.get("emp_id"); Map<String, Object> o = new LinkedHashMap<>();
        o.put("mode", "STATE"); o.put("from", label(e)); o.put("withData", b(b.get("withData")));
        o.put("clients", jdbc.queryForObject("SELECT COUNT(*) FROM client_master WHERE mapped_emp_code = ?", Integer.class, id)); o.put("areas", jdbc.queryForObject("SELECT COUNT(*) FROM area_master WHERE emp_id = ?", Integer.class, id));
        o.put("oldState", jdbc.queryForList("SELECT state_name FROM state_master WHERE oid = ?", String.class, e.get("state_id")).stream().findFirst().orElse("-")); o.put("newState", jdbc.queryForObject("SELECT state_name FROM state_master WHERE oid = ?", String.class, t.get("state")));
        return o;
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> stateExecute(Map<String, Object> b) {
        Map<String, Object> t = stateTarget(b); Map<String, Object> e = (Map<String, Object>) t.get("emp"); String id = (String) e.get("emp_id"); Long st = (Long) t.get("state"), hq = (Long) t.get("hq"); boolean withData = b(b.get("withData")); String note = s(b.get("note"));
        Map<String, Object> opts = new LinkedHashMap<>(); opts.put("stateId", st); opts.put("hqId", hq); opts.put("withData", withData);
        long batch = batch("STATE", e, null, opts, note); int clientsN = 0, areasN = 0;
        Map<String, Object> old = new LinkedHashMap<>(); old.put("state_id", e.get("state_id")); old.put("hq_id", e.get("hq_id")); Map<String, Object> nw = new LinkedHashMap<>(); nw.put("state_id", st); nw.put("hq_id", hq != null ? hq : e.get("hq_id"));
        jdbc.update("UPDATE emp_detail SET state_id = ?, hq_id = ? WHERE emp_id = ?", st, nw.get("hq_id"), id);
        Long histId = null;
        try {
            jdbc.update("UPDATE emp_assignment_history SET effective_to = ? WHERE emp_id = ? AND effective_to IS NULL AND effective_from <= ?", LocalDate.now().minusDays(1), id, LocalDate.now().minusDays(1));
            jdbc.update("INSERT INTO emp_assignment_history (emp_id, division_id, state_id, hq_id, designation_id, manager_id, effective_from, change_reason, remarks, created_by) VALUES (?,?,?,?,?,?,?,?,?,?)", id, e.get("division_id"), st, nw.get("hq_id"), e.get("designation"), e.get("manager_id"), LocalDate.now(), "STATE_CHANGE", note, me());
            histId = jdbc.queryForObject("SELECT LAST_INSERT_ID()", Long.class); nw.put("history_id", histId);
        } catch (org.springframework.dao.DataAccessException ex) { /* the history table is optional for this action */ }
        item(batch, "EMP", null, (String) e.get("emp_code"), (String) e.get("emp_name"), null, "UPDATED", old, nw, withData ? "with data" : "without data");
        if (withData) {
            for (Map<String, Object> a : jdbc.queryForList("SELECT id, area_code, area_name, state_id, hq_id FROM area_master WHERE emp_id = ?", id)) {
                Map<String, Object> o1 = new LinkedHashMap<>(); o1.put("state_id", a.get("state_id")); o1.put("hq_id", a.get("hq_id")); Map<String, Object> n1 = new LinkedHashMap<>(); n1.put("state_id", st); n1.put("hq_id", hq != null ? hq : a.get("hq_id"));
                jdbc.update("UPDATE area_master SET state_id = ?, hq_id = ?, updated_by = ? WHERE id = ?", st, n1.get("hq_id"), me(), a.get("id")); item(batch, "AREA", ((Number) a.get("id")).longValue(), (String) a.get("area_code"), (String) a.get("area_name"), null, "UPDATED", o1, n1, null); areasN++;
            }
            for (Map<String, Object> c : jdbc.queryForList("SELECT id, client_code, client_name, state_id, district_id FROM client_master WHERE mapped_emp_code = ?", id)) {
                Object oldSt = c.get("state_id"); Object newDistrict = oldSt != null && ((Number) oldSt).longValue() == st ? c.get("district_id") : null;
                Map<String, Object> o1 = new LinkedHashMap<>(); o1.put("state_id", oldSt); o1.put("district_id", c.get("district_id")); Map<String, Object> n1 = new LinkedHashMap<>(); n1.put("state_id", st); n1.put("district_id", newDistrict);
                jdbc.update("UPDATE client_master SET state_id = ?, district_id = ?, updated_by = ? WHERE id = ?", st, newDistrict, me(), c.get("id")); item(batch, "CLIENT", ((Number) c.get("id")).longValue(), (String) c.get("client_code"), (String) c.get("client_name"), null, "UPDATED", o1, n1, null); clientsN++;
            }
        }
        jdbc.update("UPDATE data_transfer_batch SET clients_n = ?, areas_moved_n = ? WHERE id = ?", clientsN, areasN, batch);
        Map<String, Object> r = new LinkedHashMap<>(); r.put("batchId", batch); r.put("clients", clientsN); r.put("areas", areasN); return r;
    }

    // ------------------------------------------------------------------ history and rollback
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> history(Map<String, String> q) {
        admin(); StringBuilder w = new StringBuilder(" WHERE 1 = 1"); List<Object> a = new ArrayList<>();
        if (s(q.get("mode")) != null) { w.append(" AND mode = ?"); a.add(q.get("mode")); }
        if (s(q.get("empId")) != null) { w.append(" AND (from_emp = ? OR to_emp = ?)"); a.add(q.get("empId")); a.add(q.get("empId")); }
        if (s(q.get("status")) != null) { w.append(" AND status = ?"); a.add(q.get("status")); }
        if (s(q.get("from")) != null) { w.append(" AND done_at >= ?"); a.add(java.sql.Date.valueOf(q.get("from"))); }
        if (s(q.get("to")) != null) { w.append(" AND done_at < ?"); a.add(java.sql.Date.valueOf(LocalDate.parse(q.get("to")).plusDays(1))); }
        return jdbc.queryForList("SELECT id, mode, from_emp AS fromEmp, from_name AS fromName, to_emp AS toEmp, to_name AS toName, note, clients_n AS clients, areas_moved_n AS areasMoved, areas_created_n AS areasCreated, status, done_by AS doneBy, done_by_user AS doneByUser, done_by_name AS doneByName, done_at AS doneAt, rolled_back_name AS rolledBackName, rolled_back_at AS rolledBackAt, options_json AS options FROM data_transfer_batch" + w + " ORDER BY id DESC LIMIT 2000", a.toArray());
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> detail(long id) {
        admin(); Map<String, Object> o = new LinkedHashMap<>(jdbc.queryForList("SELECT id, mode, from_emp AS fromEmp, from_name AS fromName, to_emp AS toEmp, to_name AS toName, note, clients_n AS clients, areas_moved_n AS areasMoved, areas_created_n AS areasCreated, status, done_by AS doneBy, done_by_user AS doneByUser, done_by_name AS doneByName, done_at AS doneAt, rolled_back_name AS rolledBackName, rolled_back_at AS rolledBackAt, rollback_note AS rollbackNote, options_json AS options FROM data_transfer_batch WHERE id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Not found")));
        o.put("items", jdbc.queryForList("SELECT id, entity, entity_id AS entityId, entity_code AS code, entity_name AS name, extra AS type, action, old_json AS oldValues, new_json AS newValues, status, note FROM data_transfer_item WHERE batch_id = ? ORDER BY id", id)); return o;
    }

    /** Puts everything of a batch back as it was. A row that was changed again after the action (or a copy that already has visits) is left alone and reported. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> rollback(long id, String note) {
        admin(); Map<String, Object> bt = jdbc.queryForList("SELECT * FROM data_transfer_batch WHERE id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Not found"));
        if ("ROLLED_BACK".equals(bt.get("status"))) throw new IllegalStateException("This action is already rolled back"); if (s(note) == null) throw new IllegalArgumentException("Please give a reason for the rollback");
        int done = 0, left = 0; String toEmp = (String) bt.get("to_emp");
        List<Map<String, Object>> items = jdbc.queryForList("SELECT * FROM data_transfer_item WHERE batch_id = ? AND status = 'APPLIED' ORDER BY id DESC", id);
        for (Map<String, Object> it : items) {
            String entity = (String) it.get("entity"), action = (String) it.get("action"); Long eid = it.get("entity_id") == null ? null : ((Number) it.get("entity_id")).longValue(); Map<String, Object> old = map((String) it.get("old_json")), nw = map((String) it.get("new_json")); String problem = null;
            try {
                if ("CLIENT".equals(entity) && "MOVED".equals(action)) problem = restore("client_master", "mapped_emp_code", eid, old, nw, "mapped_emp_code", "state_id", "district_id", "city_id");
                else if ("CLIENT".equals(entity) && "UPDATED".equals(action) && "STATE".equals(bt.get("mode"))) problem = restore("client_master", "mapped_emp_code", eid, old, nw, "state_id", "district_id");
                else if ("AREA".equals(entity) && "MOVED".equals(action)) problem = restore("area_master", "emp_id", eid, old, nw, "emp_id", "state_id", "hq_id");
                else if ("AREA".equals(entity) && "UPDATED".equals(action)) problem = restore("area_master", "emp_id", eid, old, nw, "state_id", "hq_id");
                else if ("CLIENT".equals(entity) && "CREATED".equals(action)) problem = deleteCopy("client_master", eid, "SELECT (SELECT COUNT(*) FROM dcr_client_summary WHERE client_id = ?) + (SELECT COUNT(*) FROM tour_emp_clients WHERE client_id = ?) + (SELECT COUNT(*) FROM party_sales_parent WHERE party_id = ?)");
                else if ("AREA".equals(entity) && "CREATED".equals(action)) problem = deleteCopy("area_master", eid, "SELECT (SELECT COUNT(*) FROM client_master WHERE city_id = ?) + (SELECT COUNT(*) FROM dcr_area_summary WHERE area_id = ?) + (SELECT COUNT(*) FROM tour_emp_clients WHERE area_id = ?)");
                else if ("EMP".equals(entity)) {
                    Map<String, Object> cur = jdbc.queryForMap("SELECT state_id, hq_id FROM emp_detail WHERE emp_id = ?", bt.get("from_emp"));
                    if (!same(cur.get("state_id"), nw.get("state_id")) || !same(cur.get("hq_id"), nw.get("hq_id"))) problem = "the employee's state / HQ was changed again afterwards";
                    else { jdbc.update("UPDATE emp_detail SET state_id = ?, hq_id = ? WHERE emp_id = ?", old.get("state_id"), old.get("hq_id"), bt.get("from_emp")); if (nw.get("history_id") != null) { try { jdbc.update("DELETE FROM emp_assignment_history WHERE id = ?", nw.get("history_id")); jdbc.update("UPDATE emp_assignment_history SET effective_to = NULL WHERE emp_id = ? AND effective_to = ?", bt.get("from_emp"), LocalDate.now().minusDays(1)); } catch (org.springframework.dao.DataAccessException ex) { /* history is optional */ } } }
                } else { jdbc.update("UPDATE data_transfer_item SET status = 'ROLLED_BACK' WHERE id = ?", it.get("id")); done++; continue; }   // REUSED / SKIPPED rows changed nothing
            } catch (org.springframework.dao.DataAccessException ex) { problem = "could not be restored (" + ex.getMostSpecificCause().getMessage() + ")"; }
            if (problem == null) { jdbc.update("UPDATE data_transfer_item SET status = 'ROLLED_BACK' WHERE id = ?", it.get("id")); done++; } else { jdbc.update("UPDATE data_transfer_item SET note = ? WHERE id = ?", "not rolled back: " + problem, it.get("id")); left++; }
        }
        jdbc.update("UPDATE data_transfer_batch SET status = ?, rolled_back_by = ?, rolled_back_name = ?, rolled_back_at = NOW(), rollback_note = ? WHERE id = ?", left == 0 ? "ROLLED_BACK" : "PARTIAL", me(), actorName(), note, id);
        Map<String, Object> r = new LinkedHashMap<>(); r.put("rolledBack", done); r.put("notRolledBack", left); return r;
    }
    /** Equal values: numbers by value (a JSON number may come back as an Integer where the database gives a Long), anything else as text. */
    private static boolean same(Object a, Object b) {
        if (a == null || b == null) return a == null && b == null || (a != null && a.toString().isBlank()) || (b != null && b.toString().isBlank());
        try { return new java.math.BigDecimal(a.toString()).compareTo(new java.math.BigDecimal(b.toString())) == 0; } catch (NumberFormatException e) { return a.toString().equals(b.toString()); }
    }
    private static Long num(Object o) { return o == null || o.toString().isBlank() ? null : ((Number) (o instanceof Number n ? n : Long.valueOf(o.toString()))).longValue(); }

    private String restore(String table, String ownerCol, Long id, Map<String, Object> old, Map<String, Object> nw, String... cols) {
        Map<String, Object> cur = jdbc.queryForList("SELECT * FROM " + table + " WHERE id = ?", id).stream().findFirst().orElse(null); if (cur == null) return "the record no longer exists";
        for (String c : cols) if (!same(cur.get(c), nw.get(c))) return "it was changed again afterwards (" + c + ")";
        StringBuilder sql = new StringBuilder("UPDATE " + table + " SET "); List<Object> a = new ArrayList<>(); for (String c : cols) { if (a.size() > 0) sql.append(", "); sql.append(c).append(" = ?"); a.add(old.get(c)); }
        a.add(id); jdbc.update(sql + " WHERE id = ?", a.toArray()); return null;
    }

    private String deleteCopy(String table, Long id, String usageSql) {
        int uses = usageSql.chars().filter(ch -> ch == '?').toArray().length; Object[] a = new Object[uses]; Arrays.fill(a, id);
        if (jdbc.queryForObject(usageSql, Integer.class, a) > 0) return "it is already used (visits / tour plan / sales / clients)";
        jdbc.update("DELETE FROM " + table + " WHERE id = ?", id); return null;
    }
}
