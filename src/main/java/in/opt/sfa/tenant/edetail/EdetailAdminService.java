package in.opt.sfa.tenant.edetail;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.security.Authz;
import in.opt.sfa.storage.FileStorageService;
import in.opt.sfa.tenant.context.TenantContext;
import in.opt.sfa.tenant.team.TeamScope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.*;
import java.util.stream.Collectors;

/**
 * E-detailing, the admin's side: the visual (presentation) of a product with its slides (image / video / pdf) in the order set by the admin, a slogan for every slide, the cover note and the end note,
 * the company settings (how long a slogan stays, hold or auto close ...) and who may use which presentation.
 */
@Service
public class EdetailAdminService {
    static final Map<String, String> IMAGE = Map.of("png", "image/png", "jpg", "image/jpeg", "jpeg", "image/jpeg", "gif", "image/gif", "webp", "image/webp");
    static final Map<String, String> VIDEO = Map.of("mp4", "video/mp4", "webm", "video/webm");
    private static final long MAX_IMAGE = 15L << 20, MAX_PDF = 80L << 20, MAX_VIDEO = 300L << 20;
    static final Map<String, String> DEFAULTS = new LinkedHashMap<>(Map.of("SLOGAN_MODE", "AUTO", "SLOGAN_SECONDS", "3", "AUTO_NEXT_SECONDS", "0", "COVER_DEFAULT", "Y", "END_DEFAULT", "Y", "DIRECT_SHOW", "Y"));

    private final JdbcTemplate jdbc;
    private final FileStorageService storage;

    public EdetailAdminService(JdbcTemplate jdbc, FileStorageService storage) { this.jdbc = jdbc; this.storage = storage; }

    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }
    private static int num(Object o, int dflt, int min, int max, String what) {
        if (o == null || o.toString().isBlank()) return dflt;
        try { int v = Integer.parseInt(o.toString().trim()); if (v < min || v > max) throw new NumberFormatException(); return v; } catch (NumberFormatException e) { throw new IllegalArgumentException(what + " must be a number from " + min + " to " + max); }
    }
    /** The id of the GLOBAL notes row (made when missing): its cover / end note are used by the brands that have none of their own, and by a showing of several brands. */
    long globalId() {
        List<Long> l = jdbc.queryForList("SELECT id FROM edetail_presentation WHERE is_global = 1 ORDER BY id LIMIT 1", Long.class); if (!l.isEmpty()) return l.get(0);
        jdbc.update("INSERT INTO edetail_presentation (title, is_global, is_active) VALUES ('Global notes', 1, 1)"); return jdbc.queryForObject("SELECT MAX(id) FROM edetail_presentation", Long.class);
    }
    private void tables() { try { jdbc.queryForObject("SELECT COUNT(*) FROM edetail_presentation WHERE 1 = 0", Integer.class); } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("The e-detailing tables are missing - run migration 140_edetailing.sql"); } }

    // ------------------------------------------------------------------ settings
    public Map<String, String> settings() {
        Map<String, String> m = new LinkedHashMap<>(DEFAULTS);
        try { for (Map<String, Object> r : jdbc.queryForList("SELECT setting_key, setting_value FROM edetail_setting")) m.put((String) r.get("setting_key"), String.valueOf(r.get("setting_value"))); } catch (org.springframework.dao.DataAccessException e) { /* defaults */ }
        return m;
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, String> saveSettings(Map<String, Object> b) {
        Authz.requireRole("ADMIN"); tables();
        Map<String, String> v = new LinkedHashMap<>();
        if (b.containsKey("SLOGAN_MODE")) { String m = String.valueOf(b.get("SLOGAN_MODE")).toUpperCase(); if (!List.of("AUTO", "HOLD").contains(m)) throw new IllegalArgumentException("Slogan must be AUTO (closes by itself) or HOLD (stays)"); v.put("SLOGAN_MODE", m); }
        if (b.containsKey("SLOGAN_SECONDS")) v.put("SLOGAN_SECONDS", String.valueOf(num(b.get("SLOGAN_SECONDS"), 3, 1, 60, "Slogan seconds")));
        if (b.containsKey("AUTO_NEXT_SECONDS")) v.put("AUTO_NEXT_SECONDS", String.valueOf(num(b.get("AUTO_NEXT_SECONDS"), 0, 0, 600, "Auto next seconds")));
        for (String k : List.of("COVER_DEFAULT", "END_DEFAULT", "DIRECT_SHOW")) if (b.containsKey(k)) { String y = String.valueOf(b.get(k)); if (!List.of("Y", "N").contains(y)) throw new IllegalArgumentException(k + " must be Y or N"); v.put(k, y); }
        for (Map.Entry<String, String> e : v.entrySet()) jdbc.update("INSERT INTO edetail_setting (setting_key, setting_value, updated_by, updated_at) VALUES (?,?,?,NOW()) ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value), updated_by = VALUES(updated_by), updated_at = NOW()", e.getKey(), e.getValue(), TeamScope.me());
        return settings();
    }

    // ------------------------------------------------------------------ presentations
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> list() {
        Authz.requireRole("ADMIN"); tables(); Map<String, Object> o = new LinkedHashMap<>();
        o.put("rows", jdbc.queryForList("SELECT p.id, p.title, p.brand_id AS brandId, p.description, p.is_active AS active, (SELECT COUNT(*) FROM edetail_slide s WHERE s.presentation_id = p.id AND s.is_active = 1) AS slides, (SELECT COUNT(*) FROM edetail_assign a WHERE a.presentation_id = p.id) AS assigned, (SELECT COUNT(*) FROM edetail_session x WHERE x.presentation_id = p.id OR FIND_IN_SET(p.id, x.presentation_ids)) AS showings FROM edetail_presentation p WHERE p.is_global = 0 ORDER BY p.title"));
        o.put("globalId", globalId());
        o.put("settings", settings());
        o.put("brands", jdbc.queryForList("SELECT id, brand_name AS name FROM brand_master WHERE status = 1 ORDER BY brand_name"));
        return o;
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> get(long id) {
        Authz.requireRole("ADMIN"); tables();
        Map<String, Object> p = jdbc.queryForList("SELECT id, title, description, cover_enabled AS coverEnabled, cover_title AS coverTitle, cover_text AS coverText, (cover_image_path IS NOT NULL) AS hasCoverImage, brand_id AS brandId, is_global AS isGlobal, end_enabled AS endEnabled, end_title AS endTitle, end_text AS endText, (end_image_path IS NOT NULL) AS hasEndImage, is_active AS active FROM edetail_presentation WHERE id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Presentation not found"));
        Map<String, Object> o = new LinkedHashMap<>(p);
        o.put("slides", jdbc.queryForList("SELECT id, sort_order AS sortOrder, kind, title, file_name AS fileName, file_type AS fileType, file_size AS fileSize, slogan, slogan_mode AS sloganMode, slogan_seconds AS sloganSeconds, auto_next_seconds AS autoNextSeconds, is_active AS active FROM edetail_slide WHERE presentation_id = ? ORDER BY sort_order, id", id));
        o.put("settings", settings());
        return o;
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> save(Map<String, Object> b) {
        Authz.requireRole("ADMIN"); tables();
        Long brand = b.get("brandId") == null || b.get("brandId").toString().isBlank() ? null : Long.valueOf(b.get("brandId").toString());
        Long id = b.get("id") == null || b.get("id").toString().isBlank() ? null : Long.valueOf(b.get("id").toString());
        boolean global = id != null && jdbc.queryForObject("SELECT COUNT(*) FROM edetail_presentation WHERE id = ? AND is_global = 1", Integer.class, id) > 0;
        String title;
        if (global) title = "Global notes";
        else if (id == null) {
            if (brand == null) throw new IllegalArgumentException("Choose the brand");
            title = jdbc.queryForList("SELECT brand_name FROM brand_master WHERE id = ?", String.class, brand).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Brand not found"));
            if (jdbc.queryForObject("SELECT COUNT(*) FROM edetail_presentation WHERE brand_id = ? AND is_global = 0", Integer.class, brand) > 0) throw new IllegalArgumentException("This brand already has its visuals - open it from the list");
        } else title = jdbc.queryForList("SELECT title FROM edetail_presentation WHERE id = ?", String.class, id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Presentation not found"));
        Boolean cover = tri(b.get("coverEnabled")), end = tri(b.get("endEnabled")); boolean active = !"false".equalsIgnoreCase(String.valueOf(b.getOrDefault("active", true)));
        String[] t = {limit(b.get("description"), 1000, "Description"), limit(b.get("coverTitle"), 200, "Cover title"), limit(b.get("coverText"), 1000, "Cover note"), limit(b.get("endTitle"), 200, "End title"), limit(b.get("endText"), 1000, "End note")};
        if (id == null) { jdbc.update("INSERT INTO edetail_presentation (title, description, brand_id, cover_enabled, cover_title, cover_text, end_enabled, end_title, end_text, is_active, created_by) VALUES (?,?,?,?,?,?,?,?,?,?,?)", title, t[0], brand, cover, t[1], t[2], end, t[3], t[4], active ? 1 : 0, TeamScope.me()); id = jdbc.queryForObject("SELECT MAX(id) FROM edetail_presentation", Long.class); }
        else if (jdbc.update("UPDATE edetail_presentation SET description = ?, cover_enabled = ?, cover_title = ?, cover_text = ?, end_enabled = ?, end_title = ?, end_text = ?, is_active = ?, updated_at = NOW() WHERE id = ?", t[0], cover, t[1], t[2], end, t[3], t[4], active ? 1 : 0, id) == 0) throw new IllegalArgumentException("Presentation not found");
        return Map.of("id", id);
    }
    private static Boolean tri(Object o) { return o == null || o.toString().isBlank() || "null".equals(o.toString()) ? null : "true".equalsIgnoreCase(o.toString()) || "1".equals(o.toString()) || "Y".equalsIgnoreCase(o.toString()); }
    private static String limit(Object o, int max, String what) { String v = s(o); if (v != null && v.length() > max) throw new IllegalArgumentException(what + " is too long (" + max + " characters)"); return v; }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void delete(long id) {
        Authz.requireRole("ADMIN");
        if (jdbc.queryForObject("SELECT COUNT(*) FROM edetail_presentation WHERE id = ? AND is_global = 1", Integer.class, id) > 0) throw new IllegalStateException("The global notes cannot be deleted - clear their text instead");
        if (jdbc.queryForObject("SELECT COUNT(*) FROM edetail_session WHERE presentation_id = ? OR FIND_IN_SET(?, presentation_ids)", Integer.class, id, id) > 0) throw new IllegalStateException("This presentation has been shown to clients - switch it off instead of deleting it");
        for (String path : jdbc.queryForList("SELECT file_path FROM edetail_slide WHERE presentation_id = ?", String.class, id)) removeFile(path);
        for (Map<String, Object> r : jdbc.queryForList("SELECT cover_image_path, end_image_path FROM edetail_presentation WHERE id = ?", id)) { removeFile((String) r.get("cover_image_path")); removeFile((String) r.get("end_image_path")); }
        jdbc.update("DELETE FROM edetail_presentation WHERE id = ?", id);
    }

    // ------------------------------------------------------------------ files
    private static String safeName(String original) {
        String n = original == null ? "file" : original.replace('\\', '/'); n = n.substring(n.lastIndexOf('/') + 1).replaceAll("[\\p{Cntrl}\"<>:|?*]", "_").trim();
        return n.isEmpty() ? "file" : n.length() > 150 ? n.substring(n.length() - 150) : n;
    }
    private static String ext(String name) { int d = name.lastIndexOf('.'); return d < 0 ? "" : name.substring(d + 1).toLowerCase(Locale.ROOT); }

    /** What the file is (IMAGE / VIDEO / PDF) and its type, decided by the extension from a short list and checked against the first bytes. */
    static String[] classify(String name, byte[] head, long size) {
        String e = ext(name);
        if (IMAGE.containsKey(e)) {
            if (size > MAX_IMAGE) throw new IllegalArgumentException("An image can be up to 15 MB");
            boolean ok = (e.equals("png") && head.length > 4 && (head[0] & 0xff) == 0x89 && head[1] == 'P') || ((e.equals("jpg") || e.equals("jpeg")) && head.length > 3 && (head[0] & 0xff) == 0xFF && (head[1] & 0xff) == 0xD8) || (e.equals("gif") && head.length > 3 && head[0] == 'G' && head[1] == 'I' && head[2] == 'F') || (e.equals("webp") && head.length > 12 && head[0] == 'R' && head[1] == 'I' && head[8] == 'W' && head[9] == 'E');
            if (!ok) throw new IllegalArgumentException("This is not a real ." + e + " picture"); return new String[]{"IMAGE", IMAGE.get(e)};
        }
        if (VIDEO.containsKey(e)) {
            if (size > MAX_VIDEO) throw new IllegalArgumentException("A video can be up to 300 MB");
            boolean ok = e.equals("webm") ? head.length > 4 && (head[0] & 0xff) == 0x1A && head[1] == 0x45 : head.length > 12 && head[4] == 'f' && head[5] == 't' && head[6] == 'y' && head[7] == 'p';
            if (!ok) throw new IllegalArgumentException("This is not a real ." + e + " video (use mp4 H.264 or webm)"); return new String[]{"VIDEO", VIDEO.get(e)};
        }
        if (e.equals("pdf")) {
            if (size > MAX_PDF) throw new IllegalArgumentException("A pdf can be up to 80 MB");
            if (!(head.length > 4 && head[0] == '%' && head[1] == 'P' && head[2] == 'D' && head[3] == 'F')) throw new IllegalArgumentException("This is not a real pdf file");
            return new String[]{"PDF", "application/pdf"};
        }
        throw new IllegalArgumentException("This file type is not allowed. Use png, jpg, gif, webp (picture), mp4, webm (video) or pdf");
    }

    private String store(long presId, MultipartFile f, byte[] data, String name) throws IOException {
        return storage.storeIn(TenantContext.getCompanyCode(), "edetail/" + presId, UUID.randomUUID().toString().replace("-", "") + "." + ext(name), data);
    }
    private void removeFile(String path) { if (path != null) try { storage.delete(TenantContext.getCompanyCode(), path); } catch (RuntimeException e) { /* already gone */ } }

    /** Add a slide: the file plus its title / slogan settings. The new slide goes to the end of the order. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> addSlide(long presId, MultipartFile file, Map<String, String> meta) throws IOException {
        Authz.requireRole("ADMIN"); if (jdbc.queryForObject("SELECT COUNT(*) FROM edetail_presentation WHERE id = ?", Integer.class, presId) == 0) throw new IllegalArgumentException("Presentation not found");
        if (file == null || file.isEmpty()) throw new IllegalArgumentException("Choose a file");
        String name = safeName(file.getOriginalFilename()); byte[] data = file.getBytes(); String[] c = classify(name, data, data.length);
        int sort = jdbc.queryForObject("SELECT COALESCE(MAX(sort_order), 0) + 10 FROM edetail_slide WHERE presentation_id = ?", Integer.class, presId);
        String[] sl = slogan(meta);
        jdbc.update("INSERT INTO edetail_slide (presentation_id, sort_order, kind, title, file_path, file_name, file_type, file_size, slogan, slogan_mode, slogan_seconds, auto_next_seconds) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)", presId, sort, c[0], s(meta.get("title")) == null ? name : limit(meta.get("title"), 200, "Title"), store(presId, file, data, name), name, c[1], data.length, sl[0], sl[1], intOrNull(meta.get("sloganSeconds"), 1, 60, "Slogan seconds"), intOrNull(meta.get("autoNextSeconds"), 0, 600, "Auto next seconds"));
        return Map.of("id", jdbc.queryForObject("SELECT MAX(id) FROM edetail_slide WHERE presentation_id = ?", Long.class, presId), "kind", c[0]);
    }
    private static String[] slogan(Map<String, String> m) {
        String text = limit(m.get("slogan"), 300, "Slogan"); String mode = s(m.get("sloganMode")); if (mode != null) { mode = mode.toUpperCase(); if (!List.of("DEFAULT", "AUTO", "HOLD", "NONE").contains(mode)) throw new IllegalArgumentException("Slogan mode must be DEFAULT, AUTO, HOLD or NONE"); if (mode.equals("DEFAULT")) mode = null; }
        return new String[]{text, mode};
    }
    private static Integer intOrNull(Object o, int min, int max, String what) { return o == null || o.toString().isBlank() ? null : num(o, 0, min, max, what); }

    /** Change the title / slogan / timings / on-off of a slide. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void saveSlide(long presId, long slideId, Map<String, Object> b) {
        Authz.requireRole("ADMIN");
        Map<String, String> m = new HashMap<>(); for (String k : List.of("title", "slogan", "sloganMode", "sloganSeconds", "autoNextSeconds")) m.put(k, b.get(k) == null ? null : b.get(k).toString());
        String[] sl = slogan(m);
        if (jdbc.update("UPDATE edetail_slide SET title = ?, slogan = ?, slogan_mode = ?, slogan_seconds = ?, auto_next_seconds = ?, is_active = ? WHERE id = ? AND presentation_id = ?", limit(b.get("title"), 200, "Title"), sl[0], sl[1], intOrNull(b.get("sloganSeconds"), 1, 60, "Slogan seconds"), intOrNull(b.get("autoNextSeconds"), 0, 600, "Auto next seconds"), "false".equalsIgnoreCase(String.valueOf(b.getOrDefault("active", true))) ? 0 : 1, slideId, presId) == 0) throw new IllegalArgumentException("Slide not found");
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> replaceFile(long presId, long slideId, MultipartFile file) throws IOException {
        Authz.requireRole("ADMIN"); String old = jdbc.queryForList("SELECT file_path FROM edetail_slide WHERE id = ? AND presentation_id = ?", String.class, slideId, presId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Slide not found"));
        if (file == null || file.isEmpty()) throw new IllegalArgumentException("Choose a file");
        String name = safeName(file.getOriginalFilename()); byte[] data = file.getBytes(); String[] c = classify(name, data, data.length);
        jdbc.update("UPDATE edetail_slide SET kind = ?, file_path = ?, file_name = ?, file_type = ?, file_size = ? WHERE id = ?", c[0], store(presId, file, data, name), name, c[1], data.length, slideId); removeFile(old);
        return Map.of("kind", c[0]);
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void deleteSlide(long presId, long slideId) {
        Authz.requireRole("ADMIN"); String old = jdbc.queryForList("SELECT file_path FROM edetail_slide WHERE id = ? AND presentation_id = ?", String.class, slideId, presId).stream().findFirst().orElse(null);
        jdbc.update("DELETE FROM edetail_slide WHERE id = ? AND presentation_id = ?", slideId, presId); removeFile(old);
    }

    /** The new order of the slides: the ids in the order wanted. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void order(long presId, List<?> ids) { Authz.requireRole("ADMIN"); int n = 10; for (Object o : ids) { jdbc.update("UPDATE edetail_slide SET sort_order = ? WHERE id = ? AND presentation_id = ?", n, Long.parseLong(String.valueOf(o)), presId); n += 10; } }

    /** The cover or the end note can have a picture of its own. which = cover / end. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void noteImage(long presId, String which, MultipartFile file) throws IOException {
        Authz.requireRole("ADMIN"); String col = "cover".equals(which) ? "cover" : "end".equals(which) ? "end" : null; if (col == null) throw new IllegalArgumentException("Unknown note");
        List<String> olds = jdbc.queryForList("SELECT " + col + "_image_path FROM edetail_presentation WHERE id = ?", String.class, presId); if (olds.isEmpty()) throw new IllegalArgumentException("Presentation not found");
        String old = olds.get(0);   // may be null: no picture yet (a null cannot go through a stream)
        if (file == null || file.isEmpty()) { jdbc.update("UPDATE edetail_presentation SET " + col + "_image_path = NULL, " + col + "_image_type = NULL WHERE id = ?", presId); removeFile(old); return; }
        String name = safeName(file.getOriginalFilename()); byte[] data = file.getBytes(); String[] c = classify(name, data, data.length); if (!"IMAGE".equals(c[0])) throw new IllegalArgumentException("The cover / end note picture must be a png, jpg, gif or webp picture");
        jdbc.update("UPDATE edetail_presentation SET " + col + "_image_path = ?, " + col + "_image_type = ? WHERE id = ?", store(presId, file, data, name), c[1], presId); removeFile(old);
    }

    // ------------------------------------------------------------------ who may use it
    public record Criteria(List<Long> divisions, List<Long> states, List<Long> hqs, List<Long> designations, List<String> emps) { }
    private static List<Long> longs(Object o) { List<Long> l = new ArrayList<>(); if (o instanceof List<?> x) for (Object v : x) if (v != null && !v.toString().isBlank()) l.add(Long.valueOf(v.toString())); return l; }
    private static List<String> strs(Object o) { List<String> l = new ArrayList<>(); if (o instanceof List<?> x) for (Object v : x) if (v != null && !v.toString().isBlank()) l.add(v.toString()); return l; }
    private static void in(StringBuilder sql, List<Object> a, String col, List<?> vals) { if (vals.isEmpty()) return; sql.append(" AND ").append(col).append(" IN (").append(String.join(",", Collections.nCopies(vals.size(), "?"))).append(")"); a.addAll(vals); }

    private List<String> match(Criteria c) {
        StringBuilder sql = new StringBuilder("SELECT e.emp_id FROM emp_detail e WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 AND (e.last_working_date IS NULL OR e.last_working_date >= CURDATE())"); List<Object> a = new ArrayList<>();
        in(sql, a, "e.division_id", c.divisions()); in(sql, a, "e.state_id", c.states()); in(sql, a, "e.hq_id", c.hqs()); in(sql, a, "e.designation", c.designations()); in(sql, a, "e.emp_id", c.emps());
        return jdbc.queryForList(sql.toString(), String.class, a.toArray());
    }

    /** Give a presentation to employees: any mix of division / state / HQ / designation / users (blank list = any; at least one choice is needed). From then on those users see only the presentations given to them. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> assign(long presId, Map<String, Object> b) {
        Authz.requireRole("ADMIN"); if (jdbc.queryForObject("SELECT COUNT(*) FROM edetail_presentation WHERE id = ?", Integer.class, presId) == 0) throw new IllegalArgumentException("Presentation not found");
        Criteria c = new Criteria(longs(b.get("divisions")), longs(b.get("states")), longs(b.get("hqs")), longs(b.get("designations")), strs(b.get("emps")));
        boolean any = !c.divisions().isEmpty() || !c.states().isEmpty() || !c.hqs().isEmpty() || !c.designations().isEmpty() || !c.emps().isEmpty();
        if (!any && !"true".equalsIgnoreCase(String.valueOf(b.get("everyone")))) throw new IllegalArgumentException("Choose division, state, HQ, designation or users - or tick Everyone");
        List<String> who = match(c); if (who.isEmpty()) throw new IllegalArgumentException("No employee matches this choice");
        int created = 0; for (String e : who) created += jdbc.update("INSERT IGNORE INTO edetail_assign (presentation_id, emp_id, assigned_by) VALUES (?,?,?)", presId, e, TeamScope.me());
        return Map.of("assigned", created, "alreadyHad", who.size() - created);
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> assigned(long presId) {
        Authz.requireRole("ADMIN");
        return jdbc.queryForList("SELECT a.id, e.emp_code AS empCode, e.emp_name AS empName, dv.division_name AS division, sm.state_name AS state, hq.hq_name AS hq, ds.designation, a.assigned_at AS assignedAt FROM edetail_assign a JOIN emp_detail e ON e.emp_id = a.emp_id LEFT JOIN division_master dv ON dv.oid = e.division_id LEFT JOIN state_master sm ON sm.oid = e.state_id LEFT JOIN hq_master hq ON hq.oid = e.hq_id LEFT JOIN designation_master ds ON ds.id = e.designation WHERE a.presentation_id = ? ORDER BY e.emp_name", presId);
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void unassign(long presId, long assignId) { Authz.requireRole("ADMIN"); jdbc.update("DELETE FROM edetail_assign WHERE id = ? AND presentation_id = ?", assignId, presId); }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void unassignAll(long presId) { Authz.requireRole("ADMIN"); jdbc.update("DELETE FROM edetail_assign WHERE presentation_id = ?", presId); }

    /** The lists for the pickers of the assign box. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> filters() {
        Authz.requireRole("ADMIN"); Map<String, Object> m = new LinkedHashMap<>();
        m.put("divisions", jdbc.queryForList("SELECT oid AS id, division_name AS name FROM division_master WHERE status = 'Y' ORDER BY division_name")); m.put("states", jdbc.queryForList("SELECT oid AS id, state_name AS name FROM state_master ORDER BY state_name"));
        m.put("hqs", jdbc.queryForList("SELECT oid AS id, hq_name AS name FROM hq_master ORDER BY hq_name")); m.put("designations", jdbc.queryForList("SELECT id, designation AS name FROM designation_master ORDER BY hierarchy_level, designation"));
        m.put("employees", jdbc.queryForList("SELECT e.emp_id AS id, CONCAT(e.emp_name, ' (', e.emp_code, ')') AS name FROM emp_detail e WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 ORDER BY e.emp_name"));
        return m;
    }
}
