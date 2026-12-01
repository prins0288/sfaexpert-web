package in.opt.sfa.tenant.edetail;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.tenant.context.TenantContext;
import in.opt.sfa.tenant.team.TeamScope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

/**
 * The MR's side: which presentations he may show (all of them, unless some were given to him - then only those), starting a showing for a client (from the check-in or directly), and keeping the seconds every slide was in front of the client.
 * The time is counted by the player and sent in small steps; the server keeps the largest value it has seen for each slide, so a repeated or late message can never lower it.
 */
@Service
public class EdetailPlayService {
    private static final int MAX_SECONDS_PER_VIEW = 4 * 3600;
    private final JdbcTemplate jdbc;
    private final EdetailAdminService admin;
    private final EdetailMedia media;

    public EdetailPlayService(JdbcTemplate jdbc, EdetailAdminService admin, EdetailMedia media) { this.jdbc = jdbc; this.admin = admin; this.media = media; }

    private static String me() { String m = TeamScope.me(); if (m == null) throw new ForbiddenException("Sign in again"); return m; }
    private static boolean flag(Object o) { return Boolean.TRUE.equals(o) || (o instanceof Number n && n.intValue() == 1); }

    /** The presentations this user may show. */
    private String allowedWhere(String me) {
        boolean restricted = jdbc.queryForObject("SELECT COUNT(*) FROM edetail_assign WHERE emp_id = ?", Integer.class, me) > 0;
        return restricted ? " AND p.id IN (SELECT presentation_id FROM edetail_assign WHERE emp_id = '" + me.replace("'", "''") + "')" : "";
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> list() {
        String me = me(); Map<String, Object> o = new LinkedHashMap<>(); Map<String, String> st = admin.settings();
        try {
            o.put("restricted", jdbc.queryForObject("SELECT COUNT(*) FROM edetail_assign WHERE emp_id = ?", Integer.class, me) > 0);
            o.put("rows", jdbc.queryForList("SELECT p.id, p.title, p.description, p.title AS brand, (SELECT COUNT(*) FROM edetail_slide s WHERE s.presentation_id = p.id AND s.is_active = 1) AS slides FROM edetail_presentation p WHERE p.is_global = 0 AND p.is_active = 1 AND EXISTS (SELECT 1 FROM edetail_slide s WHERE s.presentation_id = p.id AND s.is_active = 1)" + allowedWhere(me) + " ORDER BY p.title"));
        } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("The e-detailing tables are missing - run migration 140_edetailing.sql"); }
        o.put("directShow", "Y".equals(st.get("DIRECT_SHOW")));
        return o;
    }

    private boolean yes(String v) { return "Y".equals(v); }

    /** body: presentationId, source CHECKIN / DIRECT, clientKind 1 (listed) / 2 (unlisted) / 0, clientId, clientName, dcrDate, device. Returns everything the player needs. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> start(Map<String, Object> b) {
        String me = me(); long pid = b.get("presentationId") == null ? 0 : Long.parseLong(String.valueOf(b.get("presentationId"))); boolean preview = TeamScope.isAdmin() && Boolean.TRUE.equals(b.get("preview"));   // the admin looks at a presentation: nothing is recorded
        String source = String.valueOf(b.getOrDefault("source", "DIRECT")).toUpperCase(); if (!List.of("CHECKIN", "DIRECT").contains(source)) throw new IllegalArgumentException("Unknown source");
        Map<String, String> st = admin.settings(); if (!preview && "DIRECT".equals(source) && !yes(st.get("DIRECT_SHOW"))) throw new IllegalStateException("Showing a visual outside a client check-in is switched off by the administrator");
        Long planId = b.get("planId") == null || b.get("planId").toString().isBlank() ? null : Long.valueOf(b.get("planId").toString());
        List<Map<String, Object>> planSlides = null;   // a showing from a plan: exactly the slides the MR chose, in his order
        if (planId != null) {
            Map<String, Object> plan = jdbc.queryForList("SELECT * FROM edetail_plan WHERE id = ? AND emp_id = ? AND status <> 'CANCELLED'", planId, me).stream().findFirst().orElseThrow(() -> new ForbiddenException("This plan is not yours"));
            planSlides = jdbc.queryForList("SELECT s.id, s.kind, s.title, s.file_type, s.slogan, s.slogan_mode, s.slogan_seconds, s.auto_next_seconds, s.presentation_id FROM edetail_plan_slide ps JOIN edetail_slide s ON s.id = ps.slide_id WHERE ps.plan_id = ? AND s.is_active = 1 ORDER BY ps.sort_order, ps.id", planId);
            if (planSlides.isEmpty()) throw new IllegalStateException("No slide of this plan is available any more");
            b = new HashMap<>(b); List<Object> pids = new ArrayList<>(); for (Map<String, Object> r : planSlides) if (!pids.contains(r.get("presentation_id"))) pids.add(r.get("presentation_id"));
            b.put("presentationIds", pids); b.put("clientKind", plan.get("client_kind")); b.put("clientId", plan.get("client_id")); b.put("clientName", plan.get("client_name"));
        }
        if (planSlides == null && b.get("slideIds") instanceof List<?> chosen && !chosen.isEmpty()) {   // no plan, but the MR picked the slides one by one (any brands): they are shown in his order
            planSlides = new ArrayList<>(); Set<Long> seen = new HashSet<>();
            for (Object x : chosen) { long sid0 = Long.parseLong(String.valueOf(x)); if (!seen.add(sid0)) continue; planSlides.addAll(jdbc.queryForList("SELECT s.id, s.kind, s.title, s.file_type, s.slogan, s.slogan_mode, s.slogan_seconds, s.auto_next_seconds, s.presentation_id FROM edetail_slide s WHERE s.id = ? AND s.is_active = 1", sid0)); }
            if (planSlides.isEmpty()) throw new IllegalStateException("The chosen slides are not available");
            b = new HashMap<>(b); List<Object> pids = new ArrayList<>(); for (Map<String, Object> r : planSlides) if (!pids.contains(r.get("presentation_id"))) pids.add(r.get("presentation_id")); b.put("presentationIds", pids);
        }
        List<Long> ids = new ArrayList<>(); if (b.get("presentationIds") instanceof List<?> l) for (Object x : l) { long v = Long.parseLong(String.valueOf(x)); if (!ids.contains(v)) ids.add(v); } else ids.add(pid);
        if (ids.isEmpty() || ids.size() > 20) throw new IllegalArgumentException("Choose the brand(s) to show");
        List<Map<String, Object>> brands = new ArrayList<>();   // the chosen brands in the order chosen
        for (long id : ids) brands.add(jdbc.queryForList("SELECT p.* FROM edetail_presentation p WHERE p.id = ? AND p.is_global = 0" + (preview ? "" : " AND p.is_active = 1" + allowedWhere(me)), id).stream().findFirst().orElseThrow(() -> new ForbiddenException("This brand is not available for you")));
        Map<String, Object> p = brands.get(0);
        int kind = b.get("clientKind") == null ? 0 : Integer.parseInt(String.valueOf(b.get("clientKind"))); if (kind < 0 || kind > 2) throw new IllegalArgumentException("Unknown client type");
        Long clientId = b.get("clientId") == null || b.get("clientId").toString().isBlank() ? null : Long.valueOf(b.get("clientId").toString()); String clientName = b.get("clientName") == null ? null : b.get("clientName").toString().trim();
        if (kind == 1) { if (clientId == null) throw new IllegalArgumentException("Choose the client"); clientName = jdbc.queryForList("SELECT client_name FROM client_master WHERE id = ?", String.class, clientId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Client not found")); }
        else if (kind == 2) { if (clientName == null || clientName.isBlank()) throw new IllegalArgumentException("Write the name of the client"); clientId = null; } else { clientId = null; }
        if (clientName != null && clientName.length() > 200) clientName = clientName.substring(0, 200);
        if (preview) { kind = 0; clientId = null; clientName = null; source = "DIRECT"; }
        else if (kind == 0 && "CHECKIN".equals(source)) throw new IllegalArgumentException("A check-in showing needs the client");
        String device = b.get("device") == null ? null : b.get("device").toString(); if (device != null && device.length() > 150) device = device.substring(0, 150);
        java.sql.Date dcrDate = b.get("dcrDate") == null || b.get("dcrDate").toString().isBlank() ? null : java.sql.Date.valueOf(b.get("dcrDate").toString());
        String titles = brands.stream().map(x -> String.valueOf(x.get("title"))).collect(java.util.stream.Collectors.joining(", "));
        long sid = 0; if (!preview) { jdbc.update("INSERT INTO edetail_session (plan_id, emp_id, presentation_id, presentation_title, presentation_ids, client_kind, client_id, client_name, source, dcr_date, device) VALUES (?,?,?,?,?,?,?,?,?,?,?)", planId, me, ((Number) p.get("id")).longValue(), titles.length() > 200 ? titles.substring(0, 200) : titles, ids.stream().map(String::valueOf).collect(java.util.stream.Collectors.joining(",")), kind, clientId, clientName, source, dcrDate, device);
        sid = jdbc.queryForObject("SELECT MAX(id) FROM edetail_session WHERE emp_id = ?", Long.class, me); }
        Map<String, Object> glob = jdbc.queryForList("SELECT * FROM edetail_presentation WHERE is_global = 1 ORDER BY id LIMIT 1").stream().findFirst().orElse(null);
        Set<Long> allowedIds = new HashSet<>(ids); if (glob != null) allowedIds.add(((Number) glob.get("id")).longValue());
        String token = media.issue(TenantContext.getCompanyCode(), allowedIds, me); String base = "/api/public/edetail/media/" + token + "/";
        Map<String, Object> o = new LinkedHashMap<>(); o.put("sessionId", sid); o.put("title", titles); o.put("clientName", clientName);
        Map<String, Object> cfg = new LinkedHashMap<>(); cfg.put("sloganMode", st.get("SLOGAN_MODE")); cfg.put("sloganSeconds", Integer.parseInt(st.get("SLOGAN_SECONDS"))); cfg.put("autoNextSeconds", Integer.parseInt(st.get("AUTO_NEXT_SECONDS"))); o.put("settings", cfg);
        o.put("cover", noteFor("cover", brands, glob, st, titles, base)); o.put("end", noteFor("end", brands, glob, st, titles, base));
        List<Map<String, Object>> slides = new ArrayList<>();
        Map<Object, Object> brandTitle = new HashMap<>(); for (Map<String, Object> br : brands) brandTitle.put(br.get("id"), br.get("title"));
        List<Map<String, Object>> rows = new ArrayList<>();
        if (planSlides != null) rows.addAll(planSlides); else for (Map<String, Object> br : brands) rows.addAll(jdbc.queryForList("SELECT id, kind, title, file_type, slogan, slogan_mode, slogan_seconds, auto_next_seconds, presentation_id FROM edetail_slide WHERE presentation_id = ? AND is_active = 1 ORDER BY sort_order, id", br.get("id")));
        for (Map<String, Object> s : rows) {
            Map<String, Object> m = new LinkedHashMap<>(); m.put("id", s.get("id")); m.put("kind", s.get("kind")); m.put("title", s.get("title")); m.put("brand", brandTitle.get(s.get("presentation_id"))); m.put("type", s.get("file_type")); m.put("url", base + s.get("id")); m.put("slogan", s.get("slogan"));
            m.put("sloganMode", s.get("slogan_mode") == null ? st.get("SLOGAN_MODE") : s.get("slogan_mode")); m.put("sloganSeconds", s.get("slogan_seconds") == null ? Integer.parseInt(st.get("SLOGAN_SECONDS")) : s.get("slogan_seconds")); m.put("autoNextSeconds", s.get("auto_next_seconds") == null ? Integer.parseInt(st.get("AUTO_NEXT_SECONDS")) : s.get("auto_next_seconds")); slides.add(m);
        }
        if (slides.isEmpty()) throw new IllegalStateException("This presentation has no slide yet");
        o.put("planId", planId); o.put("slides", slides); return o;
    }
    private static boolean hasOwn(Map<String, Object> r, String c) { return r != null && (r.get(c + "_enabled") != null || r.get(c + "_title") != null || r.get(c + "_text") != null || r.get(c + "_image_path") != null); }
    /** Which cover / end note is shown: one brand -> its own note when it has one, else the global one; several brands -> the global note (when it has none, the first brand that has its own). */
    private Map<String, Object> noteFor(String c, List<Map<String, Object>> brands, Map<String, Object> glob, Map<String, String> st, String titles, String base) {
        Map<String, Object> src = null;
        if (brands.size() == 1) src = hasOwn(brands.get(0), c) ? brands.get(0) : glob;
        else { src = hasOwn(glob, c) ? glob : brands.stream().filter(x -> hasOwn(x, c)).findFirst().orElse(null); }
        boolean on = src == null || src.get(c + "_enabled") == null ? yes(st.get(c.equals("cover") ? "COVER_DEFAULT" : "END_DEFAULT")) : flag(src.get(c + "_enabled"));
        Object title = src == null || src.get(c + "_title") == null ? (c.equals("cover") ? titles : "Thank you") : src.get(c + "_title");
        String image = src != null && src.get(c + "_image_path") != null ? base + c + "-" + src.get("id") : null;
        return note(on, title, src == null ? null : src.get(c + "_text"), image);
    }
    private static Map<String, Object> note(boolean on, Object title, Object text, String image) { Map<String, Object> m = new LinkedHashMap<>(); m.put("enabled", on); m.put("title", title); m.put("text", text); m.put("imageUrl", image); return m; }

    private Map<String, Object> ownSession(long sid) { return jdbc.queryForList("SELECT * FROM edetail_session WHERE id = ? AND emp_id = ?", sid, me()).stream().findFirst().orElseThrow(() -> new ForbiddenException("This showing is not yours")); }

    /** body: views [{label COVER / SLIDE / END, slideId, pageNo, seconds, opens}], totalSeconds. Values only ever go up. */
    @Transactional(transactionManager = "tenantTransactionManager")
    @SuppressWarnings("unchecked")
    public Map<String, Object> progress(long sid, Map<String, Object> b, boolean finish) {
        if (sid == 0) return Map.of("ok", true);   // a preview by the admin: nothing is kept
        Map<String, Object> s = ownSession(sid); long pid = ((Number) s.get("presentation_id")).longValue();
        if (flag(s.get("ended")) && !finish) return Map.of("ok", true);   // a late message after the end changes nothing
        Set<Long> valid = new HashSet<>(jdbc.queryForList("SELECT id FROM edetail_slide WHERE presentation_id = ? OR FIND_IN_SET(presentation_id, ?)", Long.class, pid, s.get("presentation_ids") == null ? "" : s.get("presentation_ids")));
        if (b.get("views") instanceof List<?> l) for (Object o : l) {
            Map<String, Object> v = (Map<String, Object>) o; String label = String.valueOf(v.getOrDefault("label", "SLIDE")).toUpperCase(); if (!List.of("COVER", "SLIDE", "END").contains(label)) continue;
            long slideId = "SLIDE".equals(label) ? Long.parseLong(String.valueOf(v.get("slideId"))) : 0; if ("SLIDE".equals(label) && !valid.contains(slideId)) continue;
            int page = Math.max(1, Math.min(2000, Integer.parseInt(String.valueOf(v.getOrDefault("pageNo", 1))))), seconds = Math.max(0, Math.min(MAX_SECONDS_PER_VIEW, (int) Math.round(Double.parseDouble(String.valueOf(v.getOrDefault("seconds", 0)))))), opens = Math.max(0, Math.min(10000, Integer.parseInt(String.valueOf(v.getOrDefault("opens", 1)))));
            jdbc.update("INSERT INTO edetail_slide_view (session_id, label, slide_id, page_no, seconds, opens, first_at, last_at) VALUES (?,?,?,?,?,?,NOW(),NOW()) ON DUPLICATE KEY UPDATE seconds = GREATEST(seconds, VALUES(seconds)), opens = GREATEST(opens, VALUES(opens)), last_at = NOW()", sid, label, slideId, page, seconds, opens);
        }
        int total = jdbc.queryForObject("SELECT COALESCE(SUM(seconds), 0) FROM edetail_slide_view WHERE session_id = ?", Integer.class, sid), seen = jdbc.queryForObject("SELECT COUNT(DISTINCT slide_id) FROM edetail_slide_view WHERE session_id = ? AND label = 'SLIDE' AND seconds > 0", Integer.class, sid);
        if (finish) jdbc.update("UPDATE edetail_plan SET status = 'DONE', done_at = NOW() WHERE id = ? AND status = 'PLANNED'", s.get("plan_id"));
        if (finish) jdbc.update("UPDATE edetail_session SET total_seconds = ?, slides_seen = ?, ended = 1, ended_at = NOW() WHERE id = ?", total, seen, sid); else jdbc.update("UPDATE edetail_session SET total_seconds = ?, slides_seen = ? WHERE id = ?", total, seen, sid);
        return Map.of("ok", true, "totalSeconds", total);
    }

    /** What I showed to one client on one DCR day: every showing with the seconds on each slide and the slide itself (thumbnail / zoom), for the visit details of the DCR. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> forClient(String dcrDate, String clientKind, String clientId, String clientName) {
        String me = me(); List<Map<String, Object>> out = new ArrayList<>();
        try {
            StringBuilder w = new StringBuilder(" WHERE x.emp_id = ?"); List<Object> a = new ArrayList<>(List.of(me));
            if (dcrDate != null && !dcrDate.isBlank()) { w.append(" AND (x.dcr_date = ? OR (x.dcr_date IS NULL AND DATE(x.started_at) = ?))"); a.add(java.sql.Date.valueOf(dcrDate)); a.add(java.sql.Date.valueOf(dcrDate)); }
            if (clientId != null && !clientId.isBlank()) { w.append(" AND x.client_kind = 1 AND x.client_id = ?"); a.add(Long.valueOf(clientId)); }
            else if (clientName != null && !clientName.isBlank()) { w.append(" AND x.client_kind = 2 AND x.client_name = ?"); a.add(clientName); }
            else return out;
            for (Map<String, Object> x : jdbc.queryForList("SELECT x.id, x.presentation_title AS title, x.started_at AS startedAt, x.total_seconds AS totalSeconds, x.slides_seen AS slidesSeen, x.ended, x.plan_id IS NOT NULL AS planned FROM edetail_session x" + w + " ORDER BY x.id", a.toArray())) {
                List<Map<String, Object>> views = jdbc.queryForList("SELECT v.label, v.page_no AS pageNo, v.seconds, v.opens, s.id AS slideId, s.presentation_id AS presId, p.title AS brand, s.kind, COALESCE(s.title, s.file_name, CASE v.label WHEN 'COVER' THEN 'Cover note' WHEN 'END' THEN 'End note' ELSE 'Slide' END) AS slide FROM edetail_slide_view v LEFT JOIN edetail_slide s ON s.id = v.slide_id LEFT JOIN edetail_presentation p ON p.id = s.presentation_id WHERE v.session_id = ? AND v.seconds > 0 ORDER BY FIELD(v.label,'COVER','SLIDE','END'), v.first_at, v.id", x.get("id"));
                Set<Long> pres = new HashSet<>(); for (Map<String, Object> v : views) if (v.get("presId") != null) pres.add(((Number) v.get("presId")).longValue());
                if (!pres.isEmpty()) { String base = "/api/public/edetail/media/" + media.issue(TenantContext.getCompanyCode(), pres, me) + "/"; for (Map<String, Object> v : views) if (v.get("slideId") != null) v.put("url", base + v.get("slideId")); }
                x.put("views", views); out.add(x);
            }
        } catch (org.springframework.dao.DataAccessException e) { return List.of(); }
        return out;
    }

    /** My own showings of the last days, for the screen of the MR. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> mine() {
        try { return jdbc.queryForList("SELECT id, presentation_title AS presentation, client_name AS client, source, started_at AS startedAt, total_seconds AS totalSeconds, slides_seen AS slidesSeen FROM edetail_session WHERE emp_id = ? ORDER BY id DESC LIMIT 30", me()); }
        catch (org.springframework.dao.DataAccessException e) { return List.of(); }
    }
}
