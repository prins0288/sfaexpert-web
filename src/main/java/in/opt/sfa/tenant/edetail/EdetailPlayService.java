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
            o.put("rows", jdbc.queryForList("SELECT p.id, p.title, p.description, i.item_name AS product, (SELECT COUNT(*) FROM edetail_slide s WHERE s.presentation_id = p.id AND s.is_active = 1) AS slides FROM edetail_presentation p LEFT JOIN item_master i ON i.id = p.item_id WHERE p.is_active = 1 AND EXISTS (SELECT 1 FROM edetail_slide s WHERE s.presentation_id = p.id AND s.is_active = 1)" + allowedWhere(me) + " ORDER BY p.title"));
        } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("The e-detailing tables are missing - run migration 140_edetailing.sql"); }
        o.put("directShow", "Y".equals(st.get("DIRECT_SHOW")));
        return o;
    }

    private boolean yes(String v) { return "Y".equals(v); }

    /** body: presentationId, source CHECKIN / DIRECT, clientKind 1 (listed) / 2 (unlisted) / 0, clientId, clientName, dcrDate, device. Returns everything the player needs. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> start(Map<String, Object> b) {
        String me = me(); long pid = Long.parseLong(String.valueOf(b.get("presentationId"))); boolean preview = TeamScope.isAdmin() && Boolean.TRUE.equals(b.get("preview"));   // the admin looks at a presentation: nothing is recorded
        String source = String.valueOf(b.getOrDefault("source", "DIRECT")).toUpperCase(); if (!List.of("CHECKIN", "DIRECT").contains(source)) throw new IllegalArgumentException("Unknown source");
        Map<String, String> st = admin.settings(); if (!preview && "DIRECT".equals(source) && !yes(st.get("DIRECT_SHOW"))) throw new IllegalStateException("Showing a visual outside a client check-in is switched off by the administrator");
        Map<String, Object> p = jdbc.queryForList("SELECT p.*, i.item_name FROM edetail_presentation p LEFT JOIN item_master i ON i.id = p.item_id WHERE p.id = ?" + (preview ? "" : " AND p.is_active = 1" + allowedWhere(me)), pid).stream().findFirst().orElseThrow(() -> new ForbiddenException("This presentation is not available for you"));
        int kind = b.get("clientKind") == null ? 0 : Integer.parseInt(String.valueOf(b.get("clientKind"))); if (kind < 0 || kind > 2) throw new IllegalArgumentException("Unknown client type");
        Long clientId = b.get("clientId") == null || b.get("clientId").toString().isBlank() ? null : Long.valueOf(b.get("clientId").toString()); String clientName = b.get("clientName") == null ? null : b.get("clientName").toString().trim();
        if (kind == 1) { if (clientId == null) throw new IllegalArgumentException("Choose the client"); clientName = jdbc.queryForList("SELECT client_name FROM client_master WHERE id = ?", String.class, clientId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Client not found")); }
        else if (kind == 2) { if (clientName == null || clientName.isBlank()) throw new IllegalArgumentException("Write the name of the client"); clientId = null; } else { clientId = null; }
        if (clientName != null && clientName.length() > 200) clientName = clientName.substring(0, 200);
        if (preview) { kind = 0; clientId = null; clientName = null; source = "DIRECT"; }
        else if (kind == 0 && "CHECKIN".equals(source)) throw new IllegalArgumentException("A check-in showing needs the client");
        String device = b.get("device") == null ? null : b.get("device").toString(); if (device != null && device.length() > 150) device = device.substring(0, 150);
        java.sql.Date dcrDate = b.get("dcrDate") == null || b.get("dcrDate").toString().isBlank() ? null : java.sql.Date.valueOf(b.get("dcrDate").toString());
        long sid = 0; if (!preview) { jdbc.update("INSERT INTO edetail_session (emp_id, presentation_id, presentation_title, client_kind, client_id, client_name, source, dcr_date, device) VALUES (?,?,?,?,?,?,?,?,?)", me, pid, p.get("title"), kind, clientId, clientName, source, dcrDate, device);
        sid = jdbc.queryForObject("SELECT MAX(id) FROM edetail_session WHERE emp_id = ?", Long.class, me); }
        String token = media.issue(TenantContext.getCompanyCode(), pid, me); String base = "/api/public/edetail/media/" + token + "/";
        Map<String, Object> o = new LinkedHashMap<>(); o.put("sessionId", sid); o.put("title", p.get("title")); o.put("product", p.get("item_name")); o.put("clientName", clientName);
        Map<String, Object> cfg = new LinkedHashMap<>(); cfg.put("sloganMode", st.get("SLOGAN_MODE")); cfg.put("sloganSeconds", Integer.parseInt(st.get("SLOGAN_SECONDS"))); cfg.put("autoNextSeconds", Integer.parseInt(st.get("AUTO_NEXT_SECONDS"))); o.put("settings", cfg);
        boolean cover = p.get("cover_enabled") == null ? yes(st.get("COVER_DEFAULT")) : flag(p.get("cover_enabled")), end = p.get("end_enabled") == null ? yes(st.get("END_DEFAULT")) : flag(p.get("end_enabled"));
        o.put("cover", note(cover, p.get("cover_title") == null ? p.get("title") : p.get("cover_title"), p.get("cover_text"), p.get("cover_image_path") != null ? base + "cover" : null));
        o.put("end", note(end, p.get("end_title") == null ? "Thank you" : p.get("end_title"), p.get("end_text"), p.get("end_image_path") != null ? base + "end" : null));
        List<Map<String, Object>> slides = new ArrayList<>();
        for (Map<String, Object> s : jdbc.queryForList("SELECT id, kind, title, file_type, slogan, slogan_mode, slogan_seconds, auto_next_seconds FROM edetail_slide WHERE presentation_id = ? AND is_active = 1 ORDER BY sort_order, id", pid)) {
            Map<String, Object> m = new LinkedHashMap<>(); m.put("id", s.get("id")); m.put("kind", s.get("kind")); m.put("title", s.get("title")); m.put("type", s.get("file_type")); m.put("url", base + s.get("id")); m.put("slogan", s.get("slogan"));
            m.put("sloganMode", s.get("slogan_mode") == null ? st.get("SLOGAN_MODE") : s.get("slogan_mode")); m.put("sloganSeconds", s.get("slogan_seconds") == null ? Integer.parseInt(st.get("SLOGAN_SECONDS")) : s.get("slogan_seconds")); m.put("autoNextSeconds", s.get("auto_next_seconds") == null ? Integer.parseInt(st.get("AUTO_NEXT_SECONDS")) : s.get("auto_next_seconds")); slides.add(m);
        }
        if (slides.isEmpty()) throw new IllegalStateException("This presentation has no slide yet");
        o.put("slides", slides); return o;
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
        Set<Long> valid = new HashSet<>(jdbc.queryForList("SELECT id FROM edetail_slide WHERE presentation_id = ?", Long.class, pid));
        if (b.get("views") instanceof List<?> l) for (Object o : l) {
            Map<String, Object> v = (Map<String, Object>) o; String label = String.valueOf(v.getOrDefault("label", "SLIDE")).toUpperCase(); if (!List.of("COVER", "SLIDE", "END").contains(label)) continue;
            long slideId = "SLIDE".equals(label) ? Long.parseLong(String.valueOf(v.get("slideId"))) : 0; if ("SLIDE".equals(label) && !valid.contains(slideId)) continue;
            int page = Math.max(1, Math.min(2000, Integer.parseInt(String.valueOf(v.getOrDefault("pageNo", 1))))), seconds = Math.max(0, Math.min(MAX_SECONDS_PER_VIEW, (int) Math.round(Double.parseDouble(String.valueOf(v.getOrDefault("seconds", 0)))))), opens = Math.max(0, Math.min(10000, Integer.parseInt(String.valueOf(v.getOrDefault("opens", 1)))));
            jdbc.update("INSERT INTO edetail_slide_view (session_id, label, slide_id, page_no, seconds, opens, first_at, last_at) VALUES (?,?,?,?,?,?,NOW(),NOW()) ON DUPLICATE KEY UPDATE seconds = GREATEST(seconds, VALUES(seconds)), opens = GREATEST(opens, VALUES(opens)), last_at = NOW()", sid, label, slideId, page, seconds, opens);
        }
        int total = jdbc.queryForObject("SELECT COALESCE(SUM(seconds), 0) FROM edetail_slide_view WHERE session_id = ?", Integer.class, sid), seen = jdbc.queryForObject("SELECT COUNT(DISTINCT slide_id) FROM edetail_slide_view WHERE session_id = ? AND label = 'SLIDE' AND seconds > 0", Integer.class, sid);
        if (finish) jdbc.update("UPDATE edetail_session SET total_seconds = ?, slides_seen = ?, ended = 1, ended_at = NOW() WHERE id = ?", total, seen, sid); else jdbc.update("UPDATE edetail_session SET total_seconds = ?, slides_seen = ? WHERE id = ?", total, seen, sid);
        return Map.of("ok", true, "totalSeconds", total);
    }

    /** My own showings of the last days, for the screen of the MR. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> mine() {
        try { return jdbc.queryForList("SELECT id, presentation_title AS presentation, client_name AS client, source, started_at AS startedAt, total_seconds AS totalSeconds, slides_seen AS slidesSeen FROM edetail_session WHERE emp_id = ? ORDER BY id DESC LIMIT 30", me()); }
        catch (org.springframework.dao.DataAccessException e) { return List.of(); }
    }
}
