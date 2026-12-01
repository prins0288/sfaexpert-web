package in.opt.sfa.tenant.lms;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.security.Authz;
import in.opt.sfa.tenant.team.TeamScope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Giving a course to employees. The admin chooses any combination of division, state, HQ, designation and users (a blank list means "any"; the lists are combined with AND, the values inside a list with OR);
 * a manager can give only to his own team. A course can also be an "auto" rule: every employee who joins later and matches it gets it (an induction for every new joiner).
 */
@Service
public class LmsAssignService {
    private final JdbcTemplate jdbc;
    private final TeamScope scope;

    public LmsAssignService(JdbcTemplate jdbc, TeamScope scope) { this.jdbc = jdbc; this.scope = scope; }

    /** The choice of the people: lists of ids (division, state, HQ, designation) and emp ids. */
    public record Criteria(List<Long> divisions, List<Long> states, List<Long> hqs, List<Long> designations, List<String> emps) {
        boolean any() { return !divisions.isEmpty() || !states.isEmpty() || !hqs.isEmpty() || !designations.isEmpty() || !emps.isEmpty(); }
    }

    private static List<Long> longs(Object o) { List<Long> l = new ArrayList<>(); if (o instanceof List<?> x) for (Object v : x) if (v != null && !v.toString().isBlank()) l.add(Long.valueOf(v.toString())); return l; }
    private static List<Long> longsCsv(String csv) { List<Long> l = new ArrayList<>(); if (csv != null) for (String p : csv.split(",")) if (!p.isBlank()) l.add(Long.valueOf(p.trim())); return l; }
    private static List<String> strs(Object o) { List<String> l = new ArrayList<>(); if (o instanceof List<?> x) for (Object v : x) if (v != null && !v.toString().isBlank()) l.add(v.toString()); return l; }
    private static String csv(List<?> l) { return l.isEmpty() ? null : l.stream().map(String::valueOf).collect(Collectors.joining(",")); }

    @SuppressWarnings("unchecked")
    static Criteria criteria(Map<String, Object> b) { return new Criteria(longs(b.get("divisions")), longs(b.get("states")), longs(b.get("hqs")), longs(b.get("designations")), strs(b.get("emps"))); }

    private void who() { Authz.requireRole("ADMIN", "MANAGER"); }

    // ------------------------------------------------------------------ filters of the screen
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> filters() {
        who(); Map<String, Object> m = new LinkedHashMap<>();
        m.put("divisions", jdbc.queryForList("SELECT oid AS id, division_name AS name FROM division_master WHERE status = 'Y' ORDER BY division_name"));
        m.put("states", jdbc.queryForList("SELECT oid AS id, state_name AS name FROM state_master ORDER BY state_name"));
        m.put("hqs", jdbc.queryForList("SELECT oid AS id, hq_name AS name FROM hq_master ORDER BY hq_name"));
        m.put("designations", jdbc.queryForList("SELECT id, designation AS name FROM designation_master ORDER BY hierarchy_level, designation"));
        List<Map<String, Object>> emps = jdbc.queryForList("SELECT e.emp_id AS id, CONCAT(e.emp_name, ' (', e.emp_code, ')') AS name FROM emp_detail e WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 ORDER BY e.emp_name");
        m.put("employees", scope.filter(TeamScope.Scope.TEAM, emps, r -> (String) r.get("id")));
        m.put("courses", jdbc.queryForList("SELECT id, title, category, due_days AS dueDays FROM lms_course WHERE is_active = 1 ORDER BY category = 'INDUCTION' DESC, title"));
        m.put("canAuto", TeamScope.isAdmin());
        return m;
    }

    // ------------------------------------------------------------------ who matches
    /** The employees a choice reaches, inside the caller's scope (admin: everyone; manager: his team). */
    List<Map<String, Object>> match(Criteria c) {
        StringBuilder sql = new StringBuilder("SELECT e.emp_id AS empId, e.emp_code AS empCode, e.emp_name AS empName, e.date_of_joining AS doj, e.division_id AS divisionId, e.state_id AS stateId, e.hq_id AS hqId, e.designation AS designationId FROM emp_detail e WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 AND (e.last_working_date IS NULL OR e.last_working_date >= CURDATE())");
        List<Object> a = new ArrayList<>();
        in(sql, a, "e.division_id", c.divisions()); in(sql, a, "e.state_id", c.states()); in(sql, a, "e.hq_id", c.hqs()); in(sql, a, "e.designation", c.designations()); in(sql, a, "e.emp_id", c.emps());
        sql.append(" ORDER BY e.emp_name");
        return new ArrayList<>(scope.filter(TeamScope.Scope.TEAM, jdbc.queryForList(sql.toString(), a.toArray()), r -> (String) r.get("empId")));
    }
    private static void in(StringBuilder sql, List<Object> a, String col, List<?> vals) { if (vals.isEmpty()) return; sql.append(" AND ").append(col).append(" IN (").append(String.join(",", Collections.nCopies(vals.size(), "?"))).append(")"); a.addAll(vals); }

    /** Who would get it: the count and the first names, so the admin sees the effect before he gives. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> preview(Map<String, Object> b) {
        who(); Criteria c = criteria(b); List<Map<String, Object>> m = match(c);
        Long course = b.get("courseId") == null || b.get("courseId").toString().isBlank() ? null : Long.valueOf(b.get("courseId").toString());
        Set<String> already = new HashSet<>(); if (course != null) already.addAll(jdbc.queryForList("SELECT emp_id FROM lms_assignment WHERE course_id = ?", String.class, course));
        long have = m.stream().filter(r -> already.contains(r.get("empId"))).count();
        return Map.of("count", m.size(), "alreadyHave", have, "names", m.stream().limit(12).map(r -> r.get("empName") + " (" + r.get("empCode") + ")").toList(), "everyone", !c.any());
    }

    // ------------------------------------------------------------------ give
    /** body: courseId, divisions / states / hqs / designations / emps (lists), dueDate (optional), dueDays (optional), autoNew, effectiveFrom. An empty choice means everyone in the caller's scope. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> assign(Map<String, Object> b) {
        who(); long courseId = Long.parseLong(String.valueOf(b.get("courseId")));
        Map<String, Object> course = jdbc.queryForList("SELECT id, title, due_days FROM lms_course WHERE id = ? AND is_active = 1", courseId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Choose an active course"));
        Criteria c = criteria(b); boolean auto = Boolean.TRUE.equals(b.get("autoNew")) || "true".equalsIgnoreCase(String.valueOf(b.get("autoNew")));
        if (auto && !TeamScope.isAdmin()) throw new ForbiddenException("Only the admin can set the course for every new joiner");
        if (!TeamScope.isAdmin() && !c.any()) { /* a manager's "everyone" is his team */ }
        LocalDate due = b.get("dueDate") == null || b.get("dueDate").toString().isBlank() ? null : LocalDate.parse(b.get("dueDate").toString());
        Integer days = b.get("dueDays") == null || b.get("dueDays").toString().isBlank() ? (course.get("due_days") == null ? null : ((Number) course.get("due_days")).intValue()) : Integer.valueOf(b.get("dueDays").toString());
        if (due != null && due.isBefore(LocalDate.now())) throw new IllegalArgumentException("The last date cannot be in the past");
        if (due == null && days != null) due = LocalDate.now().plusDays(days);
        LocalDate from = b.get("effectiveFrom") == null || b.get("effectiveFrom").toString().isBlank() ? LocalDate.now() : LocalDate.parse(b.get("effectiveFrom").toString());
        List<Map<String, Object>> people = match(c);
        if (people.isEmpty() && !auto) throw new IllegalArgumentException("No employee matches this choice");
        String label = describe(c, auto);
        jdbc.update("INSERT INTO lms_rule (course_id, division_ids, state_ids, hq_ids, designation_ids, emp_ids, auto_new, effective_from, due_days, label, created_by) VALUES (?,?,?,?,?,?,?,?,?,?,?)", courseId, csv(c.divisions()), csv(c.states()), csv(c.hqs()), csv(c.designations()), csv(c.emps()), auto ? 1 : 0, auto ? from : null, days, label, TeamScope.me());
        long ruleId = jdbc.queryForObject("SELECT MAX(id) FROM lms_rule WHERE course_id = ?", Long.class, courseId);
        int created = 0; for (Map<String, Object> p : people) created += insert(courseId, (String) p.get("empId"), ruleId, due);
        jdbc.update("UPDATE lms_rule SET assigned_count = ? WHERE id = ?", created, ruleId);
        return Map.of("assigned", created, "alreadyHad", people.size() - created, "ruleId", ruleId);
    }

    private int insert(long courseId, String empId, Long ruleId, LocalDate due) {
        return jdbc.update("INSERT IGNORE INTO lms_assignment (course_id, emp_id, rule_id, assigned_by, due_date) VALUES (?,?,?,?,?)", courseId, empId, ruleId, TeamScope.me(), due);
    }

    private String describe(Criteria c, boolean auto) {
        List<String> p = new ArrayList<>();
        if (!c.divisions().isEmpty()) p.add("Division: " + names("SELECT division_name FROM division_master WHERE oid IN ", c.divisions()));
        if (!c.states().isEmpty()) p.add("State: " + names("SELECT state_name FROM state_master WHERE oid IN ", c.states()));
        if (!c.hqs().isEmpty()) p.add("HQ: " + names("SELECT hq_name FROM hq_master WHERE oid IN ", c.hqs()));
        if (!c.designations().isEmpty()) p.add("Designation: " + names("SELECT designation FROM designation_master WHERE id IN ", c.designations()));
        if (!c.emps().isEmpty()) p.add("Users: " + c.emps().size());
        String s = p.isEmpty() ? (TeamScope.isAdmin() ? "All employees" : "My team") : String.join(" · ", p);
        s = auto ? s + " · every new joiner" : s; return s.length() > 480 ? s.substring(0, 480) : s;
    }
    private String names(String sql, List<Long> ids) {
        List<String> n = jdbc.queryForList(sql + "(" + String.join(",", Collections.nCopies(ids.size(), "?")) + ")", String.class, ids.toArray());
        return n.size() > 4 ? String.join(", ", n.subList(0, 4)) + " +" + (n.size() - 4) : String.join(", ", n);
    }

    // ------------------------------------------------------------------ auto rules (new joiners)
    /** Called when an employee opens his learning: the active "every new joiner" rules that match him and are not given yet are given now. */
    public void applyAutoRules(String empId) {
        try {
            Map<String, Object> e = jdbc.queryForList("SELECT emp_id, date_of_joining, division_id, state_id, hq_id, designation FROM emp_detail WHERE emp_id = ? AND is_active = 1", empId).stream().findFirst().orElse(null); if (e == null) return;
            LocalDate doj = e.get("date_of_joining") == null ? null : ((java.sql.Date) e.get("date_of_joining")).toLocalDate();
            for (Map<String, Object> r : jdbc.queryForList("SELECT r.* FROM lms_rule r JOIN lms_course c ON c.id = r.course_id AND c.is_active = 1 WHERE r.auto_new = 1 AND r.is_active = 1")) {
                if (r.get("effective_from") != null && (doj == null || doj.isBefore(((java.sql.Date) r.get("effective_from")).toLocalDate()))) continue;
                if (!fits(longsCsv((String) r.get("division_ids")), e.get("division_id")) || !fits(longsCsv((String) r.get("state_ids")), e.get("state_id")) || !fits(longsCsv((String) r.get("hq_ids")), e.get("hq_id")) || !fits(longsCsv((String) r.get("designation_ids")), e.get("designation"))) continue;
                List<String> emps = r.get("emp_ids") == null ? List.of() : Arrays.asList(((String) r.get("emp_ids")).split(",")); if (!emps.isEmpty() && !emps.contains(empId)) continue;
                Integer days = r.get("due_days") == null ? null : ((Number) r.get("due_days")).intValue();
                jdbc.update("INSERT IGNORE INTO lms_assignment (course_id, emp_id, rule_id, assigned_by, due_date) VALUES (?,?,?,?,?)", r.get("course_id"), empId, r.get("id"), r.get("created_by"), days == null ? null : LocalDate.now().plusDays(days));
            }
        } catch (org.springframework.dao.DataAccessException ex) { /* tables not there yet */ }
    }
    static boolean fits(List<Long> allowed, Object value) { return allowed.isEmpty() || (value != null && allowed.contains(((Number) value).longValue())); }

    // ------------------------------------------------------------------ history and removal
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> rules(Long courseId) {
        who();
        return jdbc.queryForList("SELECT r.id, r.course_id AS courseId, c.title AS course, r.label, r.auto_new AS autoNew, r.is_active AS active, r.assigned_count AS assignedCount, r.created_at AS createdAt, e.emp_name AS createdBy FROM lms_rule r JOIN lms_course c ON c.id = r.course_id LEFT JOIN emp_detail e ON e.emp_id = r.created_by WHERE (? IS NULL OR r.course_id = ?) AND (? OR r.created_by = ?) ORDER BY r.id DESC LIMIT 100", courseId, courseId, TeamScope.isAdmin(), TeamScope.me());
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void stopRule(long id) { Authz.requireRole("ADMIN"); jdbc.update("UPDATE lms_rule SET is_active = 0 WHERE id = ?", id); }

    /** Take a course back from one employee: only while he has not started it (the admin can also remove a started one). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void unassign(long assignmentId) {
        who(); Map<String, Object> a = jdbc.queryForList("SELECT emp_id, status FROM lms_assignment WHERE id = ?", assignmentId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Not found"));
        scope.require(TeamScope.Scope.TEAM, (String) a.get("emp_id"), "This employee is not in your team");
        if (!TeamScope.isAdmin() && !"NOT_STARTED".equals(a.get("status"))) throw new IllegalStateException("The employee has already started this course - only the admin can remove it now");
        jdbc.update("DELETE FROM lms_assignment WHERE id = ?", assignmentId);
    }
}
