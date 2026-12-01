package in.opt.sfa.tenant.edetail;

import in.opt.sfa.security.Authz;
import in.opt.sfa.tenant.team.TeamScope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

/** What was shown to which client, by whom, and for how long - for the admin (everyone) and the managers (their team). */
@Service
public class EdetailReportService {
    private final JdbcTemplate jdbc;
    private final TeamScope scope;

    private final EdetailMedia media;

    public EdetailReportService(JdbcTemplate jdbc, TeamScope scope, EdetailMedia media) { this.jdbc = jdbc; this.scope = scope; this.media = media; }

    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }

    /** The filters of the screen. Managers see their team in the employee list. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> filters() {
        Authz.requireRole("ADMIN", "MANAGER"); Map<String, Object> m = new LinkedHashMap<>();
        m.put("presentations", jdbc.queryForList("SELECT id, title AS name FROM edetail_presentation WHERE is_global = 0 ORDER BY title"));
        List<Map<String, Object>> emps = jdbc.queryForList("SELECT e.emp_id AS id, CONCAT(e.emp_name, ' (', e.emp_code, ')') AS name FROM emp_detail e WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 ORDER BY e.emp_name");
        m.put("employees", scope.filter(TeamScope.Scope.TEAM_SELF, emps, r -> (String) r.get("id")));
        return m;
    }

    /** query: from, to (date of the showing), presentationId, empId, source, clientKind, q (client name). */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> sessions(Map<String, String> q) {
        Authz.requireRole("ADMIN", "MANAGER");
        StringBuilder w = new StringBuilder(" WHERE 1 = 1"); List<Object> a = new ArrayList<>();
        if (s(q.get("from")) != null) { w.append(" AND x.started_at >= ?"); a.add(java.sql.Date.valueOf(q.get("from"))); }
        if (s(q.get("to")) != null) { w.append(" AND x.started_at < ?"); a.add(java.sql.Date.valueOf(java.time.LocalDate.parse(q.get("to")).plusDays(1))); }
        if (s(q.get("presentationId")) != null) { w.append(" AND (x.presentation_id = ? OR FIND_IN_SET(?, x.presentation_ids))"); a.add(Long.valueOf(q.get("presentationId"))); a.add(q.get("presentationId")); }
        if (s(q.get("empId")) != null) { scope.require(TeamScope.Scope.TEAM_SELF, q.get("empId"), "This employee is not in your team"); w.append(" AND x.emp_id = ?"); a.add(q.get("empId")); }
        if (s(q.get("source")) != null) { w.append(" AND x.source = ?"); a.add(q.get("source")); }
        if (s(q.get("clientKind")) != null) { w.append(" AND x.client_kind = ?"); a.add(Integer.valueOf(q.get("clientKind"))); }
        if (s(q.get("q")) != null) { w.append(" AND x.client_name LIKE ?"); a.add("%" + q.get("q").replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%"); }
        List<Map<String, Object>> all = jdbc.queryForList("SELECT x.id, x.emp_id AS empId, e.emp_code AS empCode, e.emp_name AS empName, mg.emp_name AS manager, x.presentation_id AS presentationId, x.presentation_title AS presentation, x.client_kind AS clientKind, x.client_id AS clientId, x.client_name AS client, x.source, x.started_at AS startedAt, x.ended_at AS endedAt, x.total_seconds AS totalSeconds, x.slides_seen AS slidesSeen, x.ended, x.plan_id IS NOT NULL AS planned, "
                + "CASE WHEN x.plan_id IS NULL THEN (SELECT COUNT(*) FROM edetail_slide s WHERE s.is_active = 1 AND (s.presentation_id = x.presentation_id OR FIND_IN_SET(s.presentation_id, x.presentation_ids))) ELSE (SELECT COUNT(*) FROM edetail_plan_slide ps WHERE ps.plan_id = x.plan_id) END AS totalSlides FROM edetail_session x JOIN emp_detail e ON e.emp_id = x.emp_id LEFT JOIN emp_detail mg ON mg.emp_id = e.manager_id" + w + " ORDER BY x.started_at DESC LIMIT 5000", a.toArray());
        List<Map<String, Object>> rows = new ArrayList<>(scope.filter(TeamScope.Scope.TEAM_SELF, all, r -> (String) r.get("empId")));
        long seconds = 0; Set<String> clients = new HashSet<>(); int ended = 0; Map<String, long[]> byEmp = new LinkedHashMap<>(), byPres = new LinkedHashMap<>();
        for (Map<String, Object> r : rows) {
            int sec = ((Number) r.get("totalSeconds")).intValue(); seconds += sec; clients.add(r.get("clientKind") + ":" + (r.get("clientId") != null ? r.get("clientId") : r.get("client"))); if (Boolean.TRUE.equals(r.get("ended")) || (r.get("ended") instanceof Number n && n.intValue() == 1)) ended++;
            long[] e = byEmp.computeIfAbsent(r.get("empName") + " (" + r.get("empCode") + ")", k -> new long[3]); e[0]++; e[1] += sec; e[2] += ((Number) r.get("slidesSeen")).intValue();
            long[] p = byPres.computeIfAbsent(String.valueOf(r.get("presentation")), k -> new long[3]); p[0]++; p[1] += sec; p[2] += ((Number) r.get("slidesSeen")).intValue();
        }
        Map<String, Object> k = new LinkedHashMap<>(); k.put("showings", rows.size()); k.put("clients", clients.size()); k.put("totalSeconds", seconds); k.put("avgSeconds", rows.isEmpty() ? 0 : seconds / rows.size()); k.put("completed", ended);
        Map<String, Object> o = new LinkedHashMap<>(); o.put("rows", rows); o.put("kpi", k); o.put("byEmployee", summary(byEmp, "employee")); o.put("byPresentation", summary(byPres, "presentation"));
        List<Long> ids = rows.stream().map(r -> ((Number) r.get("id")).longValue()).toList();
        o.put("bySlide", ids.isEmpty() ? List.of() : bySlide(ids));
        return o;
    }
    private static List<Map<String, Object>> summary(Map<String, long[]> m, String key) { List<Map<String, Object>> l = new ArrayList<>(); for (Map.Entry<String, long[]> e : m.entrySet()) { Map<String, Object> x = new LinkedHashMap<>(); x.put(key, e.getKey()); x.put("showings", e.getValue()[0]); x.put("totalSeconds", e.getValue()[1]); x.put("avgSeconds", e.getValue()[0] == 0 ? 0 : e.getValue()[1] / e.getValue()[0]); x.put("avgSlides", e.getValue()[0] == 0 ? 0 : Math.round(e.getValue()[2] * 10.0 / e.getValue()[0]) / 10.0); l.add(x); } return l; }

    /** For the showings in the list: every slide of the presentations with how many showings reached it and the seconds spent on it (average per showing that reached it). */
    private List<Map<String, Object>> bySlide(List<Long> sessionIds) {
        String in = String.join(",", Collections.nCopies(sessionIds.size(), "?"));
        return jdbc.queryForList("SELECT COALESCE(p.title, '-') AS presentation, COALESCE(s.title, s.file_name, CONCAT('Slide ', v.slide_id)) AS slide, s.kind, s.sort_order AS sortOrder, COUNT(DISTINCT v.session_id) AS showings, SUM(v.seconds) AS totalSeconds, ROUND(SUM(v.seconds) / COUNT(DISTINCT v.session_id), 1) AS avgSeconds FROM edetail_slide_view v JOIN edetail_session x ON x.id = v.session_id LEFT JOIN edetail_slide s ON s.id = v.slide_id LEFT JOIN edetail_presentation p ON p.id = s.presentation_id WHERE v.label = 'SLIDE' AND v.seconds > 0 AND v.session_id IN (" + in + ") GROUP BY p.id, p.title, v.slide_id, s.title, s.file_name, s.kind, s.sort_order ORDER BY p.title, s.sort_order", sessionIds.toArray());
    }

    /** One showing in full: seconds on the cover, on every slide / pdf page and on the end note. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> detail(long id) {
        Authz.requireRole("ADMIN", "MANAGER");
        Map<String, Object> x = jdbc.queryForList("SELECT x.*, e.emp_code, e.emp_name FROM edetail_session x JOIN emp_detail e ON e.emp_id = x.emp_id WHERE x.id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Not found"));
        scope.require(TeamScope.Scope.TEAM_SELF, (String) x.get("emp_id"), "This employee is not in your team");
        Map<String, Object> o = new LinkedHashMap<>(); o.put("id", id); o.put("empName", x.get("emp_name")); o.put("empCode", x.get("emp_code")); o.put("presentation", x.get("presentation_title")); o.put("client", x.get("client_name")); o.put("clientKind", x.get("client_kind")); o.put("source", x.get("source")); o.put("startedAt", x.get("started_at")); o.put("endedAt", x.get("ended_at")); o.put("totalSeconds", x.get("total_seconds")); o.put("slidesSeen", x.get("slides_seen")); o.put("ended", x.get("ended")); o.put("device", x.get("device"));
        List<Map<String, Object>> views = jdbc.queryForList("SELECT v.label, v.page_no AS pageNo, v.seconds, v.opens, s.id AS slideId, s.presentation_id AS presId, p.title AS brand, s.kind, s.file_name AS fileName, COALESCE(s.title, s.file_name, CASE v.label WHEN 'COVER' THEN 'Cover note' WHEN 'END' THEN 'End note' ELSE 'Slide' END) AS slide, s.sort_order AS sortOrder FROM edetail_slide_view v LEFT JOIN edetail_slide s ON s.id = v.slide_id LEFT JOIN edetail_presentation p ON p.id = s.presentation_id WHERE v.session_id = ? ORDER BY FIELD(v.label,'COVER','SLIDE','END'), p.title, s.sort_order, v.page_no", id);
        // the admin / manager can open every slide of the showing: a short-lived media token for the brands of these slides
        Set<Long> pres = new HashSet<>(); for (Map<String, Object> v : views) if (v.get("presId") != null) pres.add(((Number) v.get("presId")).longValue());
        if (!pres.isEmpty()) { String base = "/api/public/edetail/media/" + media.issue(in.opt.sfa.tenant.context.TenantContext.getCompanyCode(), pres, TeamScope.me()) + "/"; for (Map<String, Object> v : views) if (v.get("slideId") != null) v.put("url", base + v.get("slideId")); }
        o.put("views", views);
        o.put("slideCount", jdbc.queryForObject("SELECT COUNT(*) FROM edetail_slide WHERE is_active = 1 AND (presentation_id = ? OR FIND_IN_SET(presentation_id, ?))", Integer.class, x.get("presentation_id"), x.get("presentation_ids") == null ? "" : x.get("presentation_ids")));
        return o;
    }
}
