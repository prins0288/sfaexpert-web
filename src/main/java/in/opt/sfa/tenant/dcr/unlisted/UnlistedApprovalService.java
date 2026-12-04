package in.opt.sfa.tenant.dcr.unlisted;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.security.UserContext;
import in.opt.sfa.tenant.team.TeamScope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.*;

/**
 * Unlisted clients visited in the DCR. At check-in the employee can ask to add the client to his client list; the admin (everybody) or the manager (his team) approves it here, one by one or in bulk,
 * and may put it into ANOTHER area than the one visited. On approval the client is inserted into client_master (owner = the employee), the DCR call is marked approved, and who / when / which area is written to the history.
 * A client whose name, type, category and area are already in the client list is shown as "already in list" and cannot be approved again.
 */
@Service
public class UnlistedApprovalService {
    private final JdbcTemplate jdbc;
    private final TeamScope scope;

    public UnlistedApprovalService(JdbcTemplate jdbc, TeamScope scope) { this.jdbc = jdbc; this.scope = scope; }

    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }
    private static Long l(Object o) { return s(o) == null ? null : Long.valueOf(s(o)); }
    private static String me() { return UserContext.get() == null ? null : UserContext.get().empId(); }
    private void approver() {
        if (!TeamScope.isAdmin() && !TeamScope.isManager()) throw new ForbiddenException("Only an admin or a manager can approve unlisted clients");
        try { jdbc.queryForObject("SELECT COUNT(*) FROM unlisted_approval_log WHERE 1 = 0", Integer.class); jdbc.queryForObject("SELECT COUNT(add_to_list) FROM dcr_unlisted_client_summary WHERE 1 = 0", Integer.class); }
        catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("Run migration 148_unlisted_approval.sql first"); }
    }
    private <T> List<T> mine(List<T> rows, java.util.function.Function<T, String> owner) { return TeamScope.isAdmin() ? rows : scope.filter(TeamScope.Scope.TEAM, rows, owner); }

    private StringBuilder where(Map<String, String> q, List<Object> a) {
        StringBuilder w = new StringBuilder(" WHERE p.status IN (1, 2)");   // a submitted (or approved) day only
        if (s(q.get("from")) != null) { w.append(" AND p.dcr_date >= ?"); a.add(java.sql.Date.valueOf(q.get("from"))); }
        if (s(q.get("to")) != null) { w.append(" AND p.dcr_date <= ?"); a.add(java.sql.Date.valueOf(q.get("to"))); }
        if (s(q.get("empId")) != null) { w.append(" AND u.emp_id = ?"); a.add(q.get("empId")); }
        if (s(q.get("typeId")) != null) { w.append(" AND u.client_type_id = ?"); a.add(Long.valueOf(q.get("typeId"))); }
        if (s(q.get("status")) != null) { w.append(" AND u.approval_status = ?"); a.add(Integer.valueOf(q.get("status"))); }
        if ("Y".equals(q.get("addToList"))) w.append(" AND u.add_to_list = 1"); else if ("N".equals(q.get("addToList"))) w.append(" AND u.add_to_list = 0");
        if (s(q.get("q")) != null) { w.append(" AND (u.client_name LIKE ? OR u.mobile LIKE ?)"); String like = "%" + q.get("q").replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%"; a.add(like); a.add(like); }
        return w;
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> filters() {
        approver(); Map<String, Object> m = new LinkedHashMap<>();
        List<Map<String, Object>> emps = jdbc.queryForList("SELECT e.emp_id AS id, CONCAT(e.emp_name, ' (', e.emp_code, ')') AS name FROM emp_detail e WHERE COALESCE(e.is_vacant, 0) = 0 ORDER BY e.emp_name");
        m.put("employees", mine(emps, r -> (String) r.get("id"))); m.put("types", jdbc.queryForList("SELECT oid AS id, type_name AS name FROM client_type WHERE is_active = 1 ORDER BY type_name"));
        return m;
    }

    /** Employee-wise: how many unlisted clients each employee visited and how many of them are waiting / approved / rejected. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> summary(Map<String, String> q) {
        approver(); List<Object> a = new ArrayList<>(); StringBuilder w = where(q, a);
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT u.emp_id AS empId, e.emp_code AS empCode, e.emp_name AS empName, d.designation, COUNT(*) AS total, SUM(u.add_to_list = 1) AS asked, SUM(u.add_to_list = 1 AND u.approval_status = 0) AS pending, SUM(u.approval_status = 1) AS approved, SUM(u.approval_status = 2) AS rejected, "
                + "SUM(t.dcr_tab = 'CLIENT') AS doctors, SUM(t.dcr_tab = 'RETAILER') AS retailers, SUM(t.dcr_tab = 'PARTY') AS parties "
                + "FROM dcr_unlisted_client_summary u JOIN dcr_parent_summary p ON p.dcr_id = u.dcr_id JOIN emp_detail e ON e.emp_id = u.emp_id LEFT JOIN designation_master d ON d.id = e.designation LEFT JOIN client_type t ON t.oid = u.client_type_id" + w
                + " GROUP BY u.emp_id, e.emp_code, e.emp_name, d.designation ORDER BY e.emp_name", a.toArray());
        rows = new ArrayList<>(mine(rows, r -> (String) r.get("empId")));
        long total = 0, pending = 0, approved = 0; for (Map<String, Object> r : rows) { total += ((Number) r.get("total")).longValue(); pending += ((Number) r.get("pending")).longValue(); approved += ((Number) r.get("approved")).longValue(); }
        Map<String, Object> k = new LinkedHashMap<>(); k.put("employees", rows.size()); k.put("total", total); k.put("pending", pending); k.put("approved", approved);
        Map<String, Object> o = new LinkedHashMap<>(); o.put("rows", rows); o.put("kpi", k); return o;
    }

    /** One row per unlisted call, with the client list check (is it already there for the area it will be added into). */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> list(Map<String, String> q) {
        approver(); List<Object> a = new ArrayList<>(); StringBuilder w = where(q, a);
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT u.id, u.dcr_id AS dcrId, p.dcr_date AS dcrDate, u.emp_id AS empId, e.emp_code AS empCode, e.emp_name AS empName, u.client_name AS clientName, u.client_type_id AS typeId, t.type_name AS type, u.category_id AS categoryId, cat.category_name AS category, sp.speciality_name AS speciality, u.qualification, u.mobile, u.contact_person AS contactPerson, u.address, "
                + "u.area_id AS visitAreaId, va.area_name AS visitArea, COALESCE(u.approved_area_id, u.area_id) AS areaId, ta.area_name AS area, u.add_to_list AS addToList, u.approval_status AS status, u.approved_by AS approvedBy, ab.emp_name AS approvedByName, u.approved_at AS approvedAt, u.client_id AS clientId, c.client_code AS clientCode, u.reject_reason AS rejectReason, u.checkin_lat AS lat, u.checkin_lng AS lng "
                + "FROM dcr_unlisted_client_summary u JOIN dcr_parent_summary p ON p.dcr_id = u.dcr_id JOIN emp_detail e ON e.emp_id = u.emp_id LEFT JOIN client_type t ON t.oid = u.client_type_id LEFT JOIN category_master cat ON cat.oid = u.category_id LEFT JOIN speciality_master sp ON sp.oid = u.speciality_id "
                + "LEFT JOIN area_master va ON va.id = u.area_id LEFT JOIN area_master ta ON ta.id = COALESCE(u.approved_area_id, u.area_id) LEFT JOIN emp_detail ab ON ab.emp_id = u.approved_by LEFT JOIN client_master c ON c.id = u.client_id" + w + " ORDER BY p.dcr_date DESC, u.id DESC LIMIT 3000", a.toArray());
        rows = new ArrayList<>(mine(rows, r -> (String) r.get("empId")));
        for (Map<String, Object> r : rows) if (((Number) r.get("status")).intValue() == 0) { Map<String, Object> d = duplicate((String) r.get("clientName"), l(r.get("typeId")), l(r.get("categoryId")), l(r.get("areaId"))); if (d != null) r.putAll(d); }
        int pending = 0, dup = 0; for (Map<String, Object> r : rows) { if (((Number) r.get("status")).intValue() == 0 && ((Number) r.get("addToList")).intValue() == 1) pending++; if (r.get("dupCode") != null) dup++; }
        Map<String, Object> k = new LinkedHashMap<>(); k.put("rows", rows.size()); k.put("pending", pending); k.put("alreadyListed", dup);
        Map<String, Object> o = new LinkedHashMap<>(); o.put("rows", rows); o.put("kpi", k); return o;
    }

    /** The client list entry with the same name, type, category and area, if there is one. */
    private Map<String, Object> duplicate(String name, Long type, Long category, Long area) {
        List<Map<String, Object>> l = jdbc.queryForList("SELECT c.id AS dupId, c.client_code AS dupCode, o.emp_name AS dupOwner FROM client_master c LEFT JOIN emp_detail o ON o.emp_id = c.mapped_emp_code WHERE LOWER(TRIM(c.client_name)) = LOWER(TRIM(?)) AND c.client_type_id <=> ? AND c.category_id <=> ? AND c.city_id <=> ? ORDER BY c.id LIMIT 1", name, type, category, area);
        return l.isEmpty() ? null : l.get(0);
    }

    /** Re-checks rows after the approver changed their area. body rows: [{id, areaId}]. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> check(List<Map<String, Object>> rows) {
        approver(); List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> r : rows) {
            Map<String, Object> u = jdbc.queryForList("SELECT client_name, client_type_id, category_id FROM dcr_unlisted_client_summary WHERE id = ?", l(r.get("id"))).stream().findFirst().orElse(null); if (u == null) continue;
            Map<String, Object> d = duplicate((String) u.get("client_name"), l(u.get("client_type_id")), l(u.get("category_id")), l(r.get("areaId"))); Map<String, Object> m = new LinkedHashMap<>(); m.put("id", r.get("id")); m.put("dupCode", d == null ? null : d.get("dupCode")); m.put("dupOwner", d == null ? null : d.get("dupOwner")); out.add(m);
        }
        return out;
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> areas(String empId) {
        approver();
        return jdbc.queryForList("SELECT a.id, a.area_name AS name, a.area_code AS code, a.emp_id AS owner, o.emp_name AS ownerName, (a.emp_id <=> ?) AS mine FROM area_master a LEFT JOIN emp_detail o ON o.emp_id = a.emp_id WHERE a.status = 1 AND a.approval_status = 'APPROVED' ORDER BY (a.emp_id <=> ?) DESC, a.area_name", empId, empId);
    }

    private String actorName() { String m = me(); return m == null ? null : jdbc.queryForList("SELECT emp_name FROM emp_detail WHERE emp_id = ?", String.class, m).stream().findFirst().orElse(null); }
    private void log(Map<String, Object> u, String action, Long clientId, String code, Long to, String note) {
        String user = UserContext.get() == null ? null : UserContext.get().username(), role = UserContext.role();
        jdbc.update("INSERT INTO unlisted_approval_log (summary_id, dcr_id, emp_id, client_name, client_type_id, action, client_id, client_code, area_from, area_to, by_emp, by_name, by_user, by_role, note) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
                u.get("id"), u.get("dcr_id"), u.get("emp_id"), u.get("client_name"), u.get("client_type_id"), action, clientId, code, u.get("area_id"), to, me(), actorName(), user, role, note);
    }

    /** body: items [{id, areaId}] (the area to add the client into; blank = the area visited), note. Bulk or single. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> approve(Map<String, Object> b) {
        approver(); List<?> items = b.get("items") instanceof List<?> x ? x : List.of(); if (items.isEmpty()) throw new IllegalArgumentException("Choose the clients to approve"); String note = s(b.get("note")); if (note != null && note.length() > 250) throw new IllegalArgumentException("Note is too long (250 characters)");
        int ok = 0; List<Map<String, Object>> skipped = new ArrayList<>();
        for (Object it : items) {
            @SuppressWarnings("unchecked") Map<String, Object> item = (Map<String, Object>) it; Long id = l(item.get("id"));
            Map<String, Object> u = jdbc.queryForList("SELECT * FROM dcr_unlisted_client_summary WHERE id = ?", id).stream().findFirst().orElse(null);
            if (u == null) { skip(skipped, id, "not found"); continue; }
            if (!TeamScope.isAdmin()) { try { scope.require(TeamScope.Scope.TEAM, (String) u.get("emp_id"), "This employee is not in your team"); } catch (RuntimeException e) { skip(skipped, id, "not in your team"); continue; } }
            if (((Number) u.get("approval_status")).intValue() != 0) { skip(skipped, id, "already decided"); continue; }
            if (jdbc.queryForObject("SELECT COUNT(*) FROM dcr_parent_summary WHERE dcr_id = ? AND status IN (1, 2)", Integer.class, u.get("dcr_id")) == 0) { skip(skipped, id, "the day is not submitted"); continue; }
            Long area = item.get("areaId") != null && s(item.get("areaId")) != null ? l(item.get("areaId")) : l(u.get("area_id"));
            if (area != null && jdbc.queryForObject("SELECT COUNT(*) FROM area_master WHERE id = ? AND status = 1", Integer.class, area) == 0) { skip(skipped, id, "area not found"); continue; }
            Map<String, Object> dup = duplicate((String) u.get("client_name"), l(u.get("client_type_id")), l(u.get("category_id")), area);
            if (dup != null) { Map<String, Object> m = new LinkedHashMap<>(); m.put("id", id); m.put("reason", "already in list: " + dup.get("dupCode")); skipped.add(m); continue; }
            Map<String, Object> emp = jdbc.queryForMap("SELECT emp_id, state_id FROM emp_detail WHERE emp_id = ?", u.get("emp_id"));
            Object state = area == null ? emp.get("state_id") : jdbc.queryForList("SELECT state_id FROM area_master WHERE id = ?", area).stream().findFirst().map(r -> r.get("state_id")).orElse(null); if (state == null) state = emp.get("state_id");
            String code = nextCode(l(u.get("client_type_id")));
            jdbc.update("INSERT INTO client_master (client_code, client_name, client_type_id, category_id, speciality_id, qualification, mobile_number_1, contact_person_1_name, address, latitude, longitude, state_id, city_id, mapped_emp_code, is_active, is_approved, approval_status, add_requested_by, approved_by_emp_code, approved_on, created_by, updated_by, remarks) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,1,1,'APPROVED',?,?,NOW(),?,?,?)",
                    code, ((String) u.get("client_name")).trim(), u.get("client_type_id"), u.get("category_id"), u.get("speciality_id"), u.get("qualification"), u.get("mobile"), u.get("contact_person"), u.get("address"), u.get("checkin_lat"), u.get("checkin_lng"), state, area, u.get("emp_id"), u.get("emp_id"), me(), u.get("emp_id"), me(), "added from an unlisted visit (DCR #" + u.get("dcr_id") + ")");
            long cid = jdbc.queryForObject("SELECT id FROM client_master WHERE client_code = ?", Long.class, code);
            jdbc.update("UPDATE dcr_unlisted_client_summary SET approval_status = 1, approved_by = ?, approved_at = NOW(), approved_area_id = ?, client_id = ?, reject_reason = NULL WHERE id = ?", me(), area, cid, id);
            log(u, "APPROVE", cid, code, area, note); ok++;
        }
        Map<String, Object> r = new LinkedHashMap<>(); r.put("approved", ok); r.put("skipped", skipped); return r;
    }
    private static void skip(List<Map<String, Object>> l, Long id, String why) { Map<String, Object> m = new LinkedHashMap<>(); m.put("id", id); m.put("reason", why); l.add(m); }

    private String nextCode(Long typeId) {
        String prefix = jdbc.queryForList("SELECT type_code FROM client_type WHERE oid = ?", String.class, typeId).stream().findFirst().map(x -> x.toUpperCase(Locale.ROOT).replaceAll("[^A-Z0-9]", "")).filter(x -> x.length() >= 2).map(x -> x.substring(0, 2)).orElse("CL");
        Long max = jdbc.queryForObject("SELECT MAX(CAST(SUBSTRING(client_code, ?) AS UNSIGNED)) FROM client_master WHERE client_code REGEXP ?", Long.class, prefix.length() + 1, "^" + prefix + "[0-9]+$");
        return prefix + String.format("%05d", (max == null ? 0 : max) + 1);
    }

    /** Rejects the calls (they stay unlisted). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> reject(List<?> ids, String reason) {
        approver(); if (s(reason) == null) throw new IllegalArgumentException("Please give a reason"); int ok = 0;
        for (Object id : ids == null ? List.of() : ids) {
            Map<String, Object> u = jdbc.queryForList("SELECT * FROM dcr_unlisted_client_summary WHERE id = ?", l(id)).stream().findFirst().orElse(null); if (u == null || ((Number) u.get("approval_status")).intValue() != 0) continue;
            if (!TeamScope.isAdmin() && !scope.allows(TeamScope.Scope.TEAM, (String) u.get("emp_id"))) continue;
            jdbc.update("UPDATE dcr_unlisted_client_summary SET approval_status = 2, approved_by = ?, approved_at = NOW(), reject_reason = ? WHERE id = ?", me(), reason, l(id)); log(u, "REJECT", null, null, null, reason); ok++;
        }
        return Map.of("rejected", ok);
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> history(Map<String, String> q) {
        approver(); StringBuilder w = new StringBuilder(" WHERE 1 = 1"); List<Object> a = new ArrayList<>();
        if (s(q.get("from")) != null) { w.append(" AND g.action_at >= ?"); a.add(java.sql.Date.valueOf(q.get("from"))); }
        if (s(q.get("to")) != null) { w.append(" AND g.action_at < ?"); a.add(java.sql.Date.valueOf(LocalDate.parse(q.get("to")).plusDays(1))); }
        if (s(q.get("empId")) != null) { w.append(" AND g.emp_id = ?"); a.add(q.get("empId")); }
        if (s(q.get("action")) != null) { w.append(" AND g.action = ?"); a.add(q.get("action")); }
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT g.id, g.action, g.emp_id AS empId, e.emp_code AS empCode, e.emp_name AS empName, g.client_name AS clientName, t.type_name AS type, g.client_code AS clientCode, fa.area_name AS areaFrom, ta.area_name AS areaTo, g.by_name AS byName, g.by_user AS byUser, g.by_role AS byRole, g.action_at AS actionAt, g.note FROM unlisted_approval_log g JOIN emp_detail e ON e.emp_id = g.emp_id LEFT JOIN client_type t ON t.oid = g.client_type_id LEFT JOIN area_master fa ON fa.id = g.area_from LEFT JOIN area_master ta ON ta.id = g.area_to" + w + " ORDER BY g.id DESC LIMIT 3000", a.toArray());
        return new ArrayList<>(mine(rows, r -> (String) r.get("empId")));
    }
}
