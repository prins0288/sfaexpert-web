package in.opt.sfa.tenant.lms;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.security.Authz;
import in.opt.sfa.tenant.mail.MailService;
import in.opt.sfa.tenant.team.TeamScope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;

/** The results for the admin (everyone) and the managers (their team): who has which course, how far, the marks, and the pending ones who can be reminded by mail. */
@Service
public class LmsResultService {
    private final JdbcTemplate jdbc;
    private final TeamScope scope;
    private final LmsLearnerService learner;
    private final MailService mail;

    public LmsResultService(JdbcTemplate jdbc, TeamScope scope, LmsLearnerService learner, MailService mail) { this.jdbc = jdbc; this.scope = scope; this.learner = learner; this.mail = mail; }

    private void who() { Authz.requireRole("ADMIN", "MANAGER"); }
    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }

    /** query: courseId, category, divisionId, stateId, hqId, designationId, empId, status (NOT_STARTED / IN_PROGRESS / PASSED / FAILED / PENDING / OVERDUE), from, to (assigned date). */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> results(Map<String, String> q) {
        who();
        StringBuilder w = new StringBuilder(" WHERE 1 = 1"); List<Object> a = new ArrayList<>();
        if (s(q.get("courseId")) != null) { w.append(" AND a.course_id = ?"); a.add(Long.valueOf(q.get("courseId"))); }
        if (s(q.get("category")) != null) { w.append(" AND c.category = ?"); a.add(q.get("category")); }
        if (s(q.get("divisionId")) != null) { w.append(" AND e.division_id = ?"); a.add(Long.valueOf(q.get("divisionId"))); }
        if (s(q.get("stateId")) != null) { w.append(" AND e.state_id = ?"); a.add(Long.valueOf(q.get("stateId"))); }
        if (s(q.get("hqId")) != null) { w.append(" AND e.hq_id = ?"); a.add(Long.valueOf(q.get("hqId"))); }
        if (s(q.get("designationId")) != null) { w.append(" AND e.designation = ?"); a.add(Integer.valueOf(q.get("designationId"))); }
        if (s(q.get("empId")) != null) { scope.require(TeamScope.Scope.TEAM_SELF, q.get("empId"), "This employee is not in your team"); w.append(" AND a.emp_id = ?"); a.add(q.get("empId")); }
        String st = s(q.get("status"));
        if ("PENDING".equals(st)) w.append(" AND a.status IN ('NOT_STARTED','IN_PROGRESS')"); else if ("OVERDUE".equals(st)) w.append(" AND a.status IN ('NOT_STARTED','IN_PROGRESS') AND a.due_date < CURDATE()"); else if (st != null) { w.append(" AND a.status = ?"); a.add(st); }
        if (s(q.get("from")) != null) { w.append(" AND a.assigned_at >= ?"); a.add(java.sql.Date.valueOf(q.get("from"))); }
        if (s(q.get("to")) != null) { w.append(" AND a.assigned_at < ?"); a.add(java.sql.Date.valueOf(java.time.LocalDate.parse(q.get("to")).plusDays(1))); }
        List<Map<String, Object>> all = jdbc.queryForList("SELECT a.id, a.emp_id AS empId, e.emp_code AS empCode, e.emp_name AS empName, dv.division_name AS division, sm.state_name AS state, hq.hq_name AS hq, ds.designation, mg.emp_name AS manager, c.id AS courseId, c.title AS course, c.category, a.assigned_at AS assignedAt, a.due_date AS dueDate, "
                + "a.status, a.started_at AS startedAt, a.completed_at AS completedAt, a.attempts_used AS attempts, c.max_attempts AS maxAttempts, a.best_percent AS bestPercent, a.last_percent AS lastPercent, c.pass_percent AS passPercent, "
                + "(SELECT COUNT(*) FROM lms_lesson l WHERE l.course_id = a.course_id) AS lessons, (SELECT COUNT(*) FROM lms_lesson_progress p WHERE p.assignment_id = a.id AND p.done_at IS NOT NULL) AS lessonsDone, "
                + "(a.due_date IS NOT NULL AND a.due_date < CURDATE() AND a.status IN ('NOT_STARTED','IN_PROGRESS')) AS overdue, (e.official_email IS NOT NULL AND e.official_email <> '') AS hasEmail "
                + "FROM lms_assignment a JOIN lms_course c ON c.id = a.course_id JOIN emp_detail e ON e.emp_id = a.emp_id LEFT JOIN division_master dv ON dv.oid = e.division_id LEFT JOIN state_master sm ON sm.oid = e.state_id LEFT JOIN hq_master hq ON hq.oid = e.hq_id LEFT JOIN designation_master ds ON ds.id = e.designation LEFT JOIN emp_detail mg ON mg.emp_id = e.manager_id"
                + w + " ORDER BY e.emp_name, c.title", a.toArray());
        List<Map<String, Object>> rows = new ArrayList<>(scope.filter(TeamScope.Scope.TEAM_SELF, all, r -> (String) r.get("empId")));
        int notStarted = 0, inProg = 0, passed = 0, failed = 0, overdue = 0; BigDecimal sum = BigDecimal.ZERO; int scored = 0; Map<String, int[]> byCourse = new LinkedHashMap<>(); Map<String, BigDecimal> courseSum = new HashMap<>();
        for (Map<String, Object> r : rows) {
            String s = (String) r.get("status"); int lessons = ((Number) r.get("lessons")).intValue(), done = ((Number) r.get("lessonsDone")).intValue(); r.put("progress", "PASSED".equals(s) ? 100 : lessons == 0 ? ("NOT_STARTED".equals(s) ? 0 : 50) : Math.min(100, done * 100 / lessons));
            switch (s) { case "NOT_STARTED" -> notStarted++; case "IN_PROGRESS" -> inProg++; case "PASSED" -> passed++; case "FAILED" -> failed++; default -> { } }
            if (Boolean.TRUE.equals(r.get("overdue")) || (r.get("overdue") instanceof Number n && n.intValue() == 1)) overdue++;
            if (r.get("bestPercent") != null) { sum = sum.add((BigDecimal) r.get("bestPercent")); scored++; }
            int[] c = byCourse.computeIfAbsent(r.get("course") + "", k -> new int[5]); c[0]++; if ("PASSED".equals(s)) c[1]++; else if ("FAILED".equals(s)) c[2]++; else c[3]++; if (r.get("bestPercent") != null) { c[4]++; courseSum.merge(r.get("course") + "", (BigDecimal) r.get("bestPercent"), BigDecimal::add); }
        }
        List<Map<String, Object>> cs = new ArrayList<>();
        for (Map.Entry<String, int[]> e : byCourse.entrySet()) { int[] c = e.getValue(); Map<String, Object> m = new LinkedHashMap<>(); m.put("course", e.getKey()); m.put("assigned", c[0]); m.put("passed", c[1]); m.put("failed", c[2]); m.put("pending", c[3]); m.put("passRate", c[0] == 0 ? 0 : c[1] * 100 / c[0]); m.put("avgScore", c[4] == 0 ? null : courseSum.get(e.getKey()).divide(BigDecimal.valueOf(c[4]), 1, RoundingMode.HALF_UP)); cs.add(m); }
        Map<String, Object> k = new LinkedHashMap<>(); k.put("total", rows.size()); k.put("notStarted", notStarted); k.put("inProgress", inProg); k.put("passed", passed); k.put("failed", failed); k.put("overdue", overdue); k.put("passRate", rows.isEmpty() ? 0 : passed * 100 / rows.size()); k.put("avgScore", scored == 0 ? null : sum.divide(BigDecimal.valueOf(scored), 1, RoundingMode.HALF_UP));
        Map<String, Object> out = new LinkedHashMap<>(); out.put("rows", rows); out.put("kpi", k); out.put("courses", cs); out.put("mailReady", mailReady());
        return out;
    }
    private boolean mailReady() { try { return mail.ready(); } catch (RuntimeException e) { return false; } }

    /** One assignment in full: lessons with their times, every test attempt with its marks, and the last attempt question by question (with the right answers). */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> detail(long assignmentId) throws Exception {
        who(); Map<String, Object> a = jdbc.queryForList("SELECT a.*, c.title, c.pass_percent, c.max_attempts, e.emp_code, e.emp_name FROM lms_assignment a JOIN lms_course c ON c.id = a.course_id JOIN emp_detail e ON e.emp_id = a.emp_id WHERE a.id = ?", assignmentId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Not found"));
        scope.require(TeamScope.Scope.TEAM_SELF, (String) a.get("emp_id"), "This employee is not in your team");
        Map<String, Object> o = new LinkedHashMap<>(); o.put("id", assignmentId); o.put("empName", a.get("emp_name")); o.put("empCode", a.get("emp_code")); o.put("course", a.get("title")); o.put("status", a.get("status")); o.put("assignedAt", a.get("assigned_at")); o.put("dueDate", a.get("due_date")); o.put("startedAt", a.get("started_at")); o.put("completedAt", a.get("completed_at")); o.put("passPercent", a.get("pass_percent")); o.put("attempts", a.get("attempts_used")); o.put("maxAttempts", a.get("max_attempts")); o.put("bestPercent", a.get("best_percent"));
        o.put("lessons", jdbc.queryForList("SELECT l.title, l.kind, p.opened_at AS openedAt, p.done_at AS doneAt FROM lms_lesson l LEFT JOIN lms_lesson_progress p ON p.lesson_id = l.id AND p.assignment_id = ? WHERE l.course_id = ? ORDER BY l.sort_order, l.id", assignmentId, a.get("course_id")));
        List<Map<String, Object>> ats = jdbc.queryForList("SELECT * FROM lms_attempt WHERE assignment_id = ? ORDER BY id", assignmentId); List<Map<String, Object>> list = new ArrayList<>();
        for (int i = 0; i < ats.size(); i++) { Map<String, Object> t = ats.get(i); Map<String, Object> m = new LinkedHashMap<>(); m.put("no", i + 1); m.put("startedAt", t.get("started_at")); m.put("submittedAt", t.get("submitted_at")); m.put("score", t.get("score")); m.put("total", t.get("total")); m.put("percent", t.get("percent")); m.put("passed", t.get("passed")); m.put("timeTakenSec", t.get("time_taken_sec")); m.put("review", learner.review(t, true)); list.add(m); }
        o.put("attemptList", list); return o;
    }

    /** Mail the employees whose course is still pending (not more than once a day for the same assignment). ids = assignment ids from the screen. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> remind(List<?> ids) {
        who(); if (!mailReady()) throw new IllegalStateException("The mail server is not set up - fill it in Expense Setup > Email (SMTP)");
        if (ids == null || ids.isEmpty()) throw new IllegalArgumentException("There is nobody pending in this list"); if (ids.size() > 500) throw new IllegalArgumentException("Too many at once (limit 500)");
        int sent = 0, noEmail = 0, skipped = 0, failed = 0; String err = null;
        for (Object o : ids) {
            Map<String, Object> r = jdbc.queryForList("SELECT a.id, a.emp_id, a.status, a.due_date, a.reminded_at, c.title, e.emp_name, e.official_email, (a.reminded_at IS NOT NULL AND a.reminded_at > NOW() - INTERVAL 1 DAY) AS recent FROM lms_assignment a JOIN lms_course c ON c.id = a.course_id JOIN emp_detail e ON e.emp_id = a.emp_id WHERE a.id = ?", Long.parseLong(String.valueOf(o))).stream().findFirst().orElse(null);
            if (r == null || !List.of("NOT_STARTED", "IN_PROGRESS").contains(r.get("status"))) { skipped++; continue; }
            scope.require(TeamScope.Scope.TEAM, (String) r.get("emp_id"), "This employee is not in your team");
            if (Boolean.TRUE.equals(r.get("recent")) || (r.get("recent") instanceof Number n && n.intValue() == 1)) { skipped++; continue; }
            String to = (String) r.get("official_email"); if (to == null || to.isBlank()) { noEmail++; continue; }
            String due = r.get("due_date") == null ? "" : " The last date is <b>" + r.get("due_date") + "</b>.";
            try { mail.send(to, "Training pending: " + r.get("title"), "<p>Dear " + esc(r.get("emp_name")) + ",</p><p>Your training <b>" + esc(r.get("title")) + "</b> is still pending." + due + " Please log in to the application and finish it (Learning &gt; My Learning).</p><p>Regards,<br>SFA</p>"); jdbc.update("UPDATE lms_assignment SET reminded_at = NOW() WHERE id = ?", r.get("id")); sent++; }
            catch (Exception ex) { failed++; err = ex.getCause() != null ? ex.getCause().getMessage() : ex.getMessage(); }
        }
        Map<String, Object> out = new LinkedHashMap<>(); out.put("sent", sent); out.put("noEmail", noEmail); out.put("skipped", skipped); out.put("failed", failed); out.put("error", err); return out;
    }
    private static String esc(Object o) { return o == null ? "" : o.toString().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"); }
}
