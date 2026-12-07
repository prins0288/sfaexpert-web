package in.opt.sfa.tenant.empgoal;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.security.Authz;
import in.opt.sfa.security.UserContext;
import in.opt.sfa.tenant.team.TeamScope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.*;

/**
 * Monthly targets of employees. The company defines the KINDS of target (target_type: item-wise quantities, or one figure such as sales value / calls / new clients);
 * an admin or a manager (for his team) feeds, updates, copies and deletes them; everybody sees his own. The value of an item-wise target is quantity x the rate of the chosen rate basis
 * (the item rate of the employee's state, valid in that month). Every change is written to emp_target_log.
 */
@Service
public class EmployeeTargetService {
    static final Map<String, String> RATE_COL = new LinkedHashMap<>(Map.of("PTS", "pts", "PTR", "ptr", "MRP", "mrp", "PURCHASE", "purchase_rate", "SAMPLE", "sample_rate"));
    private final JdbcTemplate jdbc;
    private final TeamScope scope;

    public EmployeeTargetService(JdbcTemplate jdbc, TeamScope scope) { this.jdbc = jdbc; this.scope = scope; }

    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }
    private static Long l(Object o) { return s(o) == null ? null : Long.valueOf(s(o)); }
    private static BigDecimal bd(Object o) { if (s(o) == null) return null; try { return new BigDecimal(s(o)); } catch (NumberFormatException e) { throw new IllegalArgumentException("Write a number"); } }
    private static String me() { return UserContext.get() == null ? null : UserContext.get().empId(); }
    private void tables() { try { jdbc.queryForObject("SELECT COUNT(*) FROM emp_target WHERE 1 = 0", Integer.class); } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("Run migration 149_employee_target.sql first"); } }
    private String actorName() { String m = me(); return m == null ? null : jdbc.queryForList("SELECT emp_name FROM emp_detail WHERE emp_id = ?", String.class, m).stream().findFirst().orElse(null); }
    /** Feeding / changing: an admin (everybody) or a manager (his team, not himself). */
    private void canFeed(String empId) { if (!TeamScope.isAdmin() && !(TeamScope.isManager() && scope.allows(TeamScope.Scope.TEAM, empId))) throw new ForbiddenException("You can set the targets of your team only"); }
    private void canSee(String empId) { scope.require(TeamScope.Scope.TEAM_SELF, empId, "This employee is not in your team"); }
    private static void ym(Integer year, List<Integer> months) { if (year == null || year < 2000 || year > 2100) throw new IllegalArgumentException("Choose the year"); if (months == null || months.isEmpty()) throw new IllegalArgumentException("Choose at least one month"); for (int m : months) if (m < 1 || m > 12) throw new IllegalArgumentException("Month must be 1 to 12"); }
    private static List<Integer> ints(Object o) { List<Integer> r = new ArrayList<>(); if (o instanceof List<?> x) for (Object v : x) if (s(v) != null) r.add(Integer.valueOf(s(v))); return r; }

    // ------------------------------------------------------------------ target types (the setting)
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> types(boolean all) {
        tables();
        return jdbc.queryForList("SELECT id, code, name, basis, unit_label AS unitLabel, rate_basis AS rateBasis, conditional_allowed AS conditionalAllowed, sort_order AS sortOrder, is_active AS active, (SELECT COUNT(*) FROM emp_target t WHERE t.type_id = target_type.id) AS used FROM target_type" + (all ? "" : " WHERE is_active = 1") + " ORDER BY sort_order, name");
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> saveType(Map<String, Object> b) {
        Authz.requireRole("ADMIN"); tables(); Long id = l(b.get("id")); String code = s(b.get("code")), name = s(b.get("name")), basis = String.valueOf(b.getOrDefault("basis", "ITEM")).toUpperCase(), rb = s(b.get("rateBasis"));
        if (name == null || name.length() > 100) throw new IllegalArgumentException("Write the name of the target (up to 100 characters)");
        if (!List.of("ITEM", "EMP").contains(basis)) throw new IllegalArgumentException("Basis must be ITEM or EMP");
        if (rb != null && !RATE_COL.containsKey(rb.toUpperCase())) throw new IllegalArgumentException("Rate basis must be one of " + String.join(", ", RATE_COL.keySet()));
        if ("EMP".equals(basis)) rb = null; else if (rb != null) rb = rb.toUpperCase();
        String unit = s(b.get("unitLabel")); if (unit != null && unit.length() > 30) throw new IllegalArgumentException("Unit is too long");
        boolean cond = "ITEM".equals(basis) && ("true".equalsIgnoreCase(String.valueOf(b.get("conditionalAllowed"))) || "1".equals(String.valueOf(b.get("conditionalAllowed"))));
        boolean active = !"false".equalsIgnoreCase(String.valueOf(b.getOrDefault("active", true))) && !"0".equals(String.valueOf(b.get("active")));
        int sort = s(b.get("sortOrder")) == null ? 100 : Integer.parseInt(s(b.get("sortOrder")));
        if (id == null) {
            if (code == null || !code.matches("[A-Za-z0-9_]{2,30}")) throw new IllegalArgumentException("Code: 2 to 30 letters, digits or _");
            if (jdbc.queryForObject("SELECT COUNT(*) FROM target_type WHERE code = ?", Integer.class, code.toUpperCase()) > 0) throw new IllegalArgumentException("This code is already used");
            jdbc.update("INSERT INTO target_type (code, name, basis, unit_label, rate_basis, conditional_allowed, sort_order, is_active, created_by) VALUES (?,?,?,?,?,?,?,?,?)", code.toUpperCase(), name, basis, unit, rb, cond ? 1 : 0, sort, active ? 1 : 0, me());
            return Map.of("id", jdbc.queryForObject("SELECT LAST_INSERT_ID()", Long.class));
        }
        Map<String, Object> cur = jdbc.queryForList("SELECT basis FROM target_type WHERE id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Target type not found"));
        if (!basis.equals(cur.get("basis")) && jdbc.queryForObject("SELECT COUNT(*) FROM emp_target WHERE type_id = ?", Integer.class, id) > 0) throw new IllegalStateException("Targets are already fed for this type - its basis (item-wise / employee) cannot change");
        jdbc.update("UPDATE target_type SET name = ?, basis = ?, unit_label = ?, rate_basis = ?, conditional_allowed = ?, sort_order = ?, is_active = ?, updated_by = ?, updated_at = NOW() WHERE id = ?", name, basis, unit, rb, cond ? 1 : 0, sort, active ? 1 : 0, me(), id);
        return Map.of("id", id);
    }

    private Map<String, Object> type(Long id) { return jdbc.queryForList("SELECT * FROM target_type WHERE id = ? AND is_active = 1", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Choose the target type")); }
    private static boolean itemWise(Map<String, Object> t) { return "ITEM".equals(t.get("basis")); }

    // ------------------------------------------------------------------ lists for the screens
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> meta() {
        tables(); Map<String, Object> m = new LinkedHashMap<>(); m.put("types", types(false));
        List<Map<String, Object>> emps = jdbc.queryForList("SELECT e.emp_id AS id, CONCAT(e.emp_name, ' (', e.emp_code, ')') AS name, e.state_id AS stateId FROM emp_detail e WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 ORDER BY e.emp_name");
        m.put("employees", scope.filter(TeamScope.Scope.TEAM_SELF, emps, r -> (String) r.get("id"))); m.put("canFeed", TeamScope.isAdmin() || TeamScope.isManager());
        m.put("feedEmployees", TeamScope.isAdmin() ? emps : scope.filter(TeamScope.Scope.TEAM, emps, r -> (String) r.get("id")));
        m.put("items", jdbc.queryForList("SELECT id, item_name AS name, item_code AS code FROM item_master WHERE status = 1 ORDER BY item_name"));
        m.put("states", jdbc.queryForList("SELECT oid AS id, state_name AS name FROM state_master ORDER BY state_name")); m.put("rateBases", RATE_COL.keySet()); m.put("me", me()); return m;
    }

    /** The rate of every item for an employee's state in a month (the state's own rate first, else All India). */
    private Map<Long, BigDecimal> rates(Long stateId, String basis, int year, int month) {
        Map<Long, BigDecimal> out = new HashMap<>(); String col = RATE_COL.get(basis == null ? "PTS" : basis); if (col == null) return out; LocalDate on = LocalDate.of(year, month, 1);
        for (Map<String, Object> r : jdbc.queryForList("SELECT item_id, " + col + " AS rate FROM item_rate WHERE status = 1 AND (state_id IS NULL OR state_id = ?) AND (effective_from IS NULL OR effective_from <= ?) AND (effective_to IS NULL OR effective_to >= ?) ORDER BY (state_id IS NULL), effective_from DESC", stateId, on, on)) {
            Long id = ((Number) r.get("item_id")).longValue(); if (!out.containsKey(id)) out.put(id, r.get("rate") == null ? BigDecimal.ZERO : (BigDecimal) r.get("rate"));
        }
        return out;
    }
    private Long stateOf(String empId) { List<Long> l = jdbc.queryForList("SELECT state_id FROM emp_detail WHERE emp_id = ?", Long.class, empId); return l.isEmpty() ? null : l.get(0); }   // (a null state cannot go through a stream)

    /** The items with the rate and what is already fed for the employee / year / month (for the feed and update screens). */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> grid(Long typeId, String empId, int year, int month, String rateBasis) {
        tables(); Map<String, Object> t = type(typeId); canSee(empId); String rb = s(rateBasis) != null ? rateBasis.toUpperCase() : (String) t.get("rate_basis");
        Map<Long, BigDecimal> rate = itemWise(t) ? rates(stateOf(empId), rb, year, month) : Map.of();
        Map<Long, Map<String, Object>> have = new HashMap<>(); for (Map<String, Object> r : jdbc.queryForList("SELECT item_id, qty, conditional FROM emp_target WHERE type_id = ? AND emp_id = ? AND t_year = ? AND t_month = ?", typeId, empId, year, month)) have.put(((Number) r.get("item_id")).longValue(), r);
        Map<String, Object> o = new LinkedHashMap<>(); o.put("type", Map.of("id", typeId, "name", t.get("name"), "basis", t.get("basis"), "unit", t.get("unit_label") == null ? "" : t.get("unit_label"), "conditionalAllowed", t.get("conditional_allowed")));
        List<Map<String, Object>> rows = new ArrayList<>();
        if (itemWise(t)) for (Map<String, Object> i : jdbc.queryForList("SELECT id, item_name AS name, item_code AS code FROM item_master WHERE status = 1 ORDER BY item_name")) {
            Long id = ((Number) i.get("id")).longValue(); Map<String, Object> r = new LinkedHashMap<>(i); r.put("rate", rate.get(id)); Map<String, Object> h = have.get(id); r.put("qty", h == null ? null : h.get("qty")); r.put("conditional", h != null && (Boolean.TRUE.equals(h.get("conditional")) || (h.get("conditional") instanceof Number n && n.intValue() == 1))); rows.add(r);
        } else { Map<String, Object> h = have.get(0L); Map<String, Object> r = new LinkedHashMap<>(); r.put("id", 0); r.put("name", t.get("name")); r.put("qty", h == null ? null : h.get("qty")); rows.add(r); }
        o.put("rows", rows); o.put("rateBasis", rb); return o;
    }

    private void log(String action, long typeId, String emp, int y, int m, long item, BigDecimal oldQ, BigDecimal newQ, String note) {
        jdbc.update("INSERT INTO emp_target_log (action, type_id, emp_id, t_year, t_month, item_id, old_qty, new_qty, by_emp, by_name, note) VALUES (?,?,?,?,?,?,?,?,?,?,?)", action, typeId, emp, y, m, item, oldQ, newQ, me(), actorName(), note);
    }

    /** One target figure: inserts / updates / (qty zero or blank) deletes. Returns 1 when something changed. */
    private int put(Map<String, Object> t, String emp, int y, int m, long item, BigDecimal qty, boolean cond, BigDecimal rate, String rb, String action, String note) {
        Map<String, Object> old = jdbc.queryForList("SELECT id, qty, conditional FROM emp_target WHERE type_id = ? AND emp_id = ? AND t_year = ? AND t_month = ? AND item_id = ?", t.get("id"), emp, y, m, item).stream().findFirst().orElse(null);
        long typeId = ((Number) t.get("id")).longValue();
        if (qty == null || qty.signum() <= 0) { if (old == null) return 0; jdbc.update("DELETE FROM emp_target WHERE id = ?", old.get("id")); log("DELETE", typeId, emp, y, m, item, (BigDecimal) old.get("qty"), null, note); return 1; }
        if (qty.compareTo(new BigDecimal("1000000000")) > 0) throw new IllegalArgumentException("The quantity is too big");
        BigDecimal value = itemWise(t) ? qty.multiply(rate == null ? BigDecimal.ZERO : rate).setScale(2, RoundingMode.HALF_UP) : qty;
        if (old != null && ((BigDecimal) old.get("qty")).compareTo(qty) == 0 && (Boolean.TRUE.equals(old.get("conditional")) || (old.get("conditional") instanceof Number n && n.intValue() == 1)) == cond) { jdbc.update("UPDATE emp_target SET rate = ?, rate_basis = ?, value = ? WHERE id = ?", rate, rb, value, old.get("id")); return 0; }
        jdbc.update("INSERT INTO emp_target (type_id, emp_id, t_year, t_month, item_id, qty, rate, rate_basis, value, conditional, created_by, updated_by, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,NOW()) ON DUPLICATE KEY UPDATE qty = VALUES(qty), rate = VALUES(rate), rate_basis = VALUES(rate_basis), value = VALUES(value), conditional = VALUES(conditional), updated_by = VALUES(updated_by), updated_at = NOW()",
                typeId, emp, y, m, item, qty, rate, rb, value, cond ? 1 : 0, me(), me());
        log(old == null ? action : "UPDATE", typeId, emp, y, m, item, old == null ? null : (BigDecimal) old.get("qty"), qty, note); return 1;
    }

    /** body: typeId, empId, year, months [], rateBasis, rows [{itemId, qty, conditional}] (one row without itemId for a target of the employee). The same figures go into every chosen month. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> feed(Map<String, Object> b) {
        tables(); Map<String, Object> t = type(l(b.get("typeId"))); String emp = s(b.get("empId")); if (emp == null || jdbc.queryForObject("SELECT COUNT(*) FROM emp_detail WHERE emp_id = ?", Integer.class, emp) == 0) throw new IllegalArgumentException("Choose the employee"); canFeed(emp);
        Integer year = s(b.get("year")) == null ? null : Integer.valueOf(s(b.get("year"))); List<Integer> months = ints(b.get("months")); ym(year, months);
        String rb = itemWise(t) ? (s(b.get("rateBasis")) != null ? s(b.get("rateBasis")).toUpperCase() : (String) t.get("rate_basis")) : null; if (itemWise(t) && (rb == null || !RATE_COL.containsKey(rb))) throw new IllegalArgumentException("Choose the rate");
        List<?> rows = b.get("rows") instanceof List<?> x ? x : List.of(); if (rows.isEmpty()) throw new IllegalArgumentException("Nothing to save");
        Long st = stateOf(emp); int changed = 0, figures = 0; boolean canCond = b(t.get("conditional_allowed"));
        for (int m : months) {
            Map<Long, BigDecimal> rate = itemWise(t) ? rates(st, rb, year, m) : Map.of();
            for (Object o : rows) { @SuppressWarnings("unchecked") Map<String, Object> r = (Map<String, Object>) o; long item = itemWise(t) ? Optional.ofNullable(l(r.get("itemId"))).orElseThrow(() -> new IllegalArgumentException("Item missing")) : 0L;
                if (itemWise(t) && jdbc.queryForObject("SELECT COUNT(*) FROM item_master WHERE id = ?", Integer.class, item) == 0) throw new IllegalArgumentException("Item not found");
                BigDecimal q = bd(r.get("qty")); if (q != null && q.signum() < 0) throw new IllegalArgumentException("A target cannot be negative"); if (q != null && q.signum() > 0) figures++;
                changed += put(t, emp, year, m, item, q, canCond && b(r.get("conditional")), itemWise(t) ? rate.getOrDefault(item, BigDecimal.ZERO) : null, rb, "FEED", null); }
        }
        return Map.of("changed", changed, "figures", figures, "months", months.size());
    }
    private static boolean b(Object o) { return o instanceof Boolean x ? x : o != null && ("true".equalsIgnoreCase(o.toString()) || "1".equals(o.toString())); }

    /** Copies the targets of one employee / year / month(s) to other employees, a year and months. body: typeId, fromEmp, fromYear, fromMonths, toEmps, toYear, toMonths, overwrite. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> copy(Map<String, Object> b) {
        tables(); Map<String, Object> t = type(l(b.get("typeId"))); String from = s(b.get("fromEmp")); canSee(from);
        Integer fy = Integer.valueOf(s(b.get("fromYear"))), ty = Integer.valueOf(s(b.get("toYear"))); List<Integer> fm = ints(b.get("fromMonths")), tm = ints(b.get("toMonths")); ym(fy, fm); ym(ty, tm);
        List<String> emps = new ArrayList<>(); if (b.get("toEmps") instanceof List<?> x) for (Object o : x) if (s(o) != null) emps.add(s(o)); if (emps.isEmpty()) throw new IllegalArgumentException("Choose the employees to copy to");
        boolean over = b(b.get("overwrite")); int changed = 0, skipped = 0;
        for (String e : emps) {
            canFeed(e);
            for (int month : tm) {
                int srcMonth = fm.size() == 1 ? fm.get(0) : month;   // several source months: each goes to the same month number
                List<Map<String, Object>> src = jdbc.queryForList("SELECT item_id, qty, conditional, rate_basis FROM emp_target WHERE type_id = ? AND emp_id = ? AND t_year = ? AND t_month = ?", t.get("id"), from, fy, srcMonth);
                if (src.isEmpty()) { skipped++; continue; }
                if (!over && jdbc.queryForObject("SELECT COUNT(*) FROM emp_target WHERE type_id = ? AND emp_id = ? AND t_year = ? AND t_month = ?", Integer.class, t.get("id"), e, ty, month) > 0) { skipped++; continue; }
                Map<Long, BigDecimal> rate = itemWise(t) ? rates(stateOf(e), (String) src.get(0).get("rate_basis"), ty, month) : Map.of();
                for (Map<String, Object> r : src) { long item = ((Number) r.get("item_id")).longValue(); changed += put(t, e, ty, month, item, (BigDecimal) r.get("qty"), b(r.get("conditional")), itemWise(t) ? rate.getOrDefault(item, BigDecimal.ZERO) : null, (String) r.get("rate_basis"), "COPY", "copied from " + from + " " + fy + "-" + srcMonth); }
            }
        }
        return Map.of("changed", changed, "skippedMonths", skipped);
    }

    /** body: typeId, empIds, year, months, itemIds (optional: only these items). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> delete(Map<String, Object> b) {
        tables(); Map<String, Object> t = type(l(b.get("typeId"))); Integer year = Integer.valueOf(s(b.get("year"))); List<Integer> months = ints(b.get("months")); ym(year, months);
        List<String> emps = new ArrayList<>(); if (b.get("empIds") instanceof List<?> x) for (Object o : x) if (s(o) != null) emps.add(s(o)); if (emps.isEmpty()) throw new IllegalArgumentException("Choose the employees");
        Set<Long> items = new HashSet<>(); if (b.get("itemIds") instanceof List<?> x) for (Object o : x) if (s(o) != null) items.add(Long.valueOf(s(o)));
        int n = 0;
        for (String e : emps) { canFeed(e); for (int m : months) for (Map<String, Object> r : jdbc.queryForList("SELECT id, item_id, qty FROM emp_target WHERE type_id = ? AND emp_id = ? AND t_year = ? AND t_month = ?", t.get("id"), e, year, m)) {
            long item = ((Number) r.get("item_id")).longValue(); if (!items.isEmpty() && !items.contains(item)) continue;
            jdbc.update("DELETE FROM emp_target WHERE id = ?", r.get("id")); log("DELETE", ((Number) t.get("id")).longValue(), e, year, m, item, (BigDecimal) r.get("qty"), null, null); n++; } }
        return Map.of("deleted", n);
    }

    // ------------------------------------------------------------------ view
    /** One employee: items x months (quantity and value), with totals. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> view(Long typeId, String empId, int year, List<Integer> months) {
        tables(); Map<String, Object> t = type(typeId); canSee(empId); if (months.isEmpty()) for (int i = 1; i <= 12; i++) months.add(i);
        Map<String, Object> o = new LinkedHashMap<>(); o.put("type", Map.of("name", t.get("name"), "basis", t.get("basis"), "unit", t.get("unit_label") == null ? "" : t.get("unit_label"))); o.put("months", months);
        Map<Long, Map<String, Object>> rows = new LinkedHashMap<>(); BigDecimal tq = BigDecimal.ZERO, tv = BigDecimal.ZERO;
        for (Map<String, Object> r : jdbc.queryForList("SELECT x.item_id, COALESCE(i.item_name, ?) AS item, x.t_month AS m, x.qty, x.value, x.rate, x.conditional FROM emp_target x LEFT JOIN item_master i ON i.id = x.item_id WHERE x.type_id = ? AND x.emp_id = ? AND x.t_year = ? AND x.t_month IN (" + String.join(",", months.stream().map(String::valueOf).toList()) + ") ORDER BY item, x.t_month", t.get("name"), typeId, empId, year)) {
            long id = ((Number) r.get("item_id")).longValue(); Map<String, Object> row = rows.computeIfAbsent(id, k -> { Map<String, Object> m = new LinkedHashMap<>(); m.put("itemId", id); m.put("item", r.get("item")); m.put("rate", r.get("rate")); m.put("cells", new LinkedHashMap<Integer, Object>()); m.put("qty", BigDecimal.ZERO); m.put("value", BigDecimal.ZERO); return m; });
            @SuppressWarnings("unchecked") Map<Integer, Object> cells = (Map<Integer, Object>) row.get("cells"); cells.put(((Number) r.get("m")).intValue(), Map.of("qty", r.get("qty"), "value", r.get("value")));
            row.put("qty", ((BigDecimal) row.get("qty")).add((BigDecimal) r.get("qty"))); row.put("value", ((BigDecimal) row.get("value")).add((BigDecimal) r.get("value"))); tq = tq.add((BigDecimal) r.get("qty")); tv = tv.add((BigDecimal) r.get("value"));
        }
        o.put("rows", new ArrayList<>(rows.values())); o.put("totalQty", tq); o.put("totalValue", tv); return o;
    }

    /** Everybody in the scope: grouped by item or by employee, per month and in total. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> viewAll(Map<String, Object> q) {
        tables(); Map<String, Object> t = type(l(q.get("typeId"))); int year = Integer.parseInt(s(q.get("year"))); List<Integer> months = ints(q.get("months")); if (months.isEmpty()) for (int i = 1; i <= 12; i++) months.add(i);
        StringBuilder w = new StringBuilder(" WHERE x.type_id = ? AND x.t_year = ? AND x.t_month IN (" + String.join(",", months.stream().map(String::valueOf).toList()) + ")"); List<Object> a = new ArrayList<>(List.of(t.get("id"), year));
        if (l(q.get("stateId")) != null) { w.append(" AND e.state_id = ?"); a.add(l(q.get("stateId"))); }
        if (q.get("empIds") instanceof List<?> x && !x.isEmpty()) { w.append(" AND x.emp_id IN (" + String.join(",", Collections.nCopies(x.size(), "?")) + ")"); a.addAll(x.stream().map(Object::toString).toList()); }
        if (q.get("itemIds") instanceof List<?> x && !x.isEmpty()) { w.append(" AND x.item_id IN (" + String.join(",", x.stream().map(v -> String.valueOf(Long.valueOf(v.toString()))).toList()) + ")"); }
        boolean byEmp = "EMPLOYEE".equalsIgnoreCase(String.valueOf(q.get("groupBy"))) || !itemWise(t);
        List<Map<String, Object>> raw = jdbc.queryForList("SELECT x.emp_id, e.emp_code, e.emp_name, x.item_id, COALESCE(i.item_name, ?) AS item, x.t_month AS m, x.qty, x.value, x.rate FROM emp_target x JOIN emp_detail e ON e.emp_id = x.emp_id LEFT JOIN item_master i ON i.id = x.item_id" + w + " ORDER BY " + (byEmp ? "e.emp_name" : "item") + ", x.t_month", prepend(t.get("name"), a));
        raw = new ArrayList<>(scope.filter(TeamScope.Scope.TEAM_SELF, raw, r -> (String) r.get("emp_id")));
        Map<String, Map<String, Object>> groups = new LinkedHashMap<>(); BigDecimal tq = BigDecimal.ZERO, tv = BigDecimal.ZERO;
        for (Map<String, Object> r : raw) {
            String key = byEmp ? (String) r.get("emp_id") : String.valueOf(r.get("item_id")); Map<String, Object> g = groups.computeIfAbsent(key, k -> { Map<String, Object> m = new LinkedHashMap<>(); m.put("key", key); m.put("name", byEmp ? r.get("emp_name") : r.get("item")); m.put("code", byEmp ? r.get("emp_code") : null); m.put("rate", byEmp ? null : r.get("rate")); m.put("cells", new LinkedHashMap<Integer, Object>()); m.put("qty", BigDecimal.ZERO); m.put("value", BigDecimal.ZERO); return m; });
            @SuppressWarnings("unchecked") Map<Integer, Map<String, BigDecimal>> cells = (Map<Integer, Map<String, BigDecimal>>) (Map<?, ?>) g.get("cells"); int m = ((Number) r.get("m")).intValue();
            Map<String, BigDecimal> c = cells.computeIfAbsent(m, k -> new HashMap<>(Map.of("qty", BigDecimal.ZERO, "value", BigDecimal.ZERO))); c.put("qty", c.get("qty").add((BigDecimal) r.get("qty"))); c.put("value", c.get("value").add((BigDecimal) r.get("value")));
            g.put("qty", ((BigDecimal) g.get("qty")).add((BigDecimal) r.get("qty"))); g.put("value", ((BigDecimal) g.get("value")).add((BigDecimal) r.get("value"))); tq = tq.add((BigDecimal) r.get("qty")); tv = tv.add((BigDecimal) r.get("value"));
        }
        Map<String, Object> o = new LinkedHashMap<>(); o.put("type", Map.of("name", t.get("name"), "basis", t.get("basis"), "unit", t.get("unit_label") == null ? "" : t.get("unit_label"))); o.put("groupBy", byEmp ? "EMPLOYEE" : "ITEM"); o.put("months", months); o.put("rows", new ArrayList<>(groups.values())); o.put("totalQty", tq); o.put("totalValue", tv); return o;
    }
    private static Object[] prepend(Object first, List<Object> rest) { List<Object> l = new ArrayList<>(); l.add(first); l.addAll(rest); return l.toArray(); }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> history(Map<String, String> q) {
        tables(); if (!TeamScope.isAdmin() && !TeamScope.isManager()) throw new ForbiddenException("Only an admin or a manager can see the history");
        StringBuilder w = new StringBuilder(" WHERE 1 = 1"); List<Object> a = new ArrayList<>();
        if (s(q.get("empId")) != null) { w.append(" AND g.emp_id = ?"); a.add(q.get("empId")); }
        if (s(q.get("year")) != null) { w.append(" AND g.t_year = ?"); a.add(Integer.valueOf(q.get("year"))); }
        if (s(q.get("typeId")) != null) { w.append(" AND g.type_id = ?"); a.add(Long.valueOf(q.get("typeId"))); }
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT g.id, g.action, g.at_time AS at, tt.name AS type, e.emp_code AS empCode, e.emp_name AS empName, g.emp_id AS empId, g.t_year AS year, g.t_month AS month, COALESCE(i.item_name, '-') AS item, g.old_qty AS oldQty, g.new_qty AS newQty, g.by_name AS byName, g.note FROM emp_target_log g JOIN target_type tt ON tt.id = g.type_id JOIN emp_detail e ON e.emp_id = g.emp_id LEFT JOIN item_master i ON i.id = g.item_id" + w + " ORDER BY g.id DESC LIMIT 2000", a.toArray());
        return TeamScope.isAdmin() ? rows : new ArrayList<>(scope.filter(TeamScope.Scope.TEAM, rows, r -> (String) r.get("empId")));
    }
}
