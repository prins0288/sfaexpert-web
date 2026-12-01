package in.opt.sfa.tenant.lms;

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

/** Courses, lessons and test questions (the admin's side of the LMS). */
@Service
public class LmsCourseService {
    static final List<String> CATEGORIES = List.of("INDUCTION", "TRAINING", "PRODUCT", "COMPLIANCE", "OTHER");
    private static final Map<String, String> FILE_TYPES = Map.ofEntries(Map.entry("pdf", "application/pdf"), Map.entry("ppt", "application/vnd.ms-powerpoint"), Map.entry("pptx", "application/vnd.openxmlformats-officedocument.presentationml.presentation"),
            Map.entry("doc", "application/msword"), Map.entry("docx", "application/vnd.openxmlformats-officedocument.wordprocessingml.document"), Map.entry("xls", "application/vnd.ms-excel"), Map.entry("xlsx", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"),
            Map.entry("png", "image/png"), Map.entry("jpg", "image/jpeg"), Map.entry("jpeg", "image/jpeg"), Map.entry("gif", "image/gif"), Map.entry("webp", "image/webp"));
    private static final long MAX_FILE = 25L * 1024 * 1024;

    private final JdbcTemplate jdbc;
    private final FileStorageService storage;

    public LmsCourseService(JdbcTemplate jdbc, FileStorageService storage) { this.jdbc = jdbc; this.storage = storage; }

    private static String me() { return TeamScope.me(); }
    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }
    private static int num(Object o, int dflt, int min, int max, String what) {
        if (o == null || o.toString().isBlank()) return dflt;
        try { int v = Integer.parseInt(o.toString().trim()); if (v < min || v > max) throw new NumberFormatException(); return v; } catch (NumberFormatException e) { throw new IllegalArgumentException(what + " must be a number from " + min + " to " + max); }
    }
    private static boolean flag(Object o, boolean dflt) { return o == null ? dflt : Boolean.TRUE.equals(o) || "1".equals(o.toString()) || "true".equalsIgnoreCase(o.toString()); }
    private void tables() { try { jdbc.queryForObject("SELECT COUNT(*) FROM lms_course WHERE 1 = 0", Integer.class); } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("The LMS tables are missing - run migration 138_lms.sql"); } }

    // ------------------------------------------------------------------ courses
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> list(boolean activeOnly) {
        tables();
        return jdbc.queryForList("SELECT c.id, c.title, c.description, c.category, c.pass_percent AS passPercent, c.max_attempts AS maxAttempts, c.time_limit_min AS timeLimitMin, c.due_days AS dueDays, c.shuffle, c.certificate, c.is_active AS active, "
                + "(SELECT COUNT(*) FROM lms_lesson l WHERE l.course_id = c.id) AS lessons, (SELECT COUNT(*) FROM lms_question q WHERE q.course_id = c.id) AS questions, "
                + "(SELECT COUNT(*) FROM lms_assignment a WHERE a.course_id = c.id) AS assigned, (SELECT COUNT(*) FROM lms_assignment a WHERE a.course_id = c.id AND a.passed = 1) AS passed "
                + "FROM lms_course c" + (activeOnly ? " WHERE c.is_active = 1" : "") + " ORDER BY c.category = 'INDUCTION' DESC, c.title");
    }

    /** One course with its lessons and questions. The right answers are shown only to the admin. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> get(long id) {
        Authz.requireRole("ADMIN"); tables();
        Map<String, Object> c = jdbc.queryForList("SELECT id, title, description, category, pass_percent AS passPercent, max_attempts AS maxAttempts, time_limit_min AS timeLimitMin, due_days AS dueDays, shuffle, certificate, is_active AS active FROM lms_course WHERE id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Course not found"));
        Map<String, Object> o = new LinkedHashMap<>(c);
        o.put("lessons", jdbc.queryForList("SELECT id, sort_order AS sortOrder, title, kind, content_html AS contentHtml, url, file_name AS fileName, file_type AS fileType, file_size AS fileSize, min_seconds AS minSeconds FROM lms_lesson WHERE course_id = ? ORDER BY sort_order, id", id));
        List<Map<String, Object>> qs = jdbc.queryForList("SELECT id, sort_order AS sortOrder, q_text AS text, q_type AS type, marks, explanation FROM lms_question WHERE course_id = ? ORDER BY sort_order, id", id);
        for (Map<String, Object> q : qs) q.put("options", jdbc.queryForList("SELECT id, opt_text AS text, is_correct AS correct FROM lms_option WHERE question_id = ? ORDER BY sort_order, id", q.get("id")));
        o.put("questions", qs);
        return o;
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> save(Map<String, Object> b) {
        Authz.requireRole("ADMIN"); tables();
        String title = s(b.get("title")); if (title == null || title.length() > 200) throw new IllegalArgumentException("Give the course a title (up to 200 characters)");
        String cat = String.valueOf(b.getOrDefault("category", "TRAINING")).toUpperCase(); if (!CATEGORIES.contains(cat)) throw new IllegalArgumentException("Choose a category");
        int pass = num(b.get("passPercent"), 70, 1, 100, "Pass percentage"), max = num(b.get("maxAttempts"), 3, 0, 20, "Attempts"), limit = num(b.get("timeLimitMin"), 0, 0, 600, "Time limit");
        Integer due = b.get("dueDays") == null || b.get("dueDays").toString().isBlank() ? null : num(b.get("dueDays"), 0, 1, 365, "Days to finish");
        String desc = s(b.get("description")); if (desc != null && desc.length() > 3000) throw new IllegalArgumentException("The description is too long");
        Long id = b.get("id") == null || b.get("id").toString().isBlank() ? null : Long.valueOf(b.get("id").toString());
        if (id == null) { jdbc.update("INSERT INTO lms_course (title, description, category, pass_percent, max_attempts, time_limit_min, due_days, shuffle, certificate, is_active, created_by) VALUES (?,?,?,?,?,?,?,?,?,?,?)", title, desc, cat, pass, max, limit, due, flag(b.get("shuffle"), true) ? 1 : 0, flag(b.get("certificate"), true) ? 1 : 0, flag(b.get("active"), true) ? 1 : 0, me()); id = jdbc.queryForObject("SELECT MAX(id) FROM lms_course", Long.class); }
        else { if (jdbc.update("UPDATE lms_course SET title = ?, description = ?, category = ?, pass_percent = ?, max_attempts = ?, time_limit_min = ?, due_days = ?, shuffle = ?, certificate = ?, is_active = ?, updated_at = NOW() WHERE id = ?", title, desc, cat, pass, max, limit, due, flag(b.get("shuffle"), true) ? 1 : 0, flag(b.get("certificate"), true) ? 1 : 0, flag(b.get("active"), true) ? 1 : 0, id) == 0) throw new IllegalArgumentException("Course not found"); }
        return Map.of("id", id);
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void delete(long id) {
        Authz.requireRole("ADMIN");
        if (jdbc.queryForObject("SELECT COUNT(*) FROM lms_assignment WHERE course_id = ?", Integer.class, id) > 0) throw new IllegalStateException("This course has been given to employees - switch it off instead of deleting it");
        jdbc.queryForList("SELECT file_path FROM lms_lesson WHERE course_id = ? AND file_path IS NOT NULL", String.class, id).forEach(this::removeFile);
        jdbc.update("DELETE FROM lms_course WHERE id = ?", id);
    }

    // ------------------------------------------------------------------ lessons
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> saveLesson(long courseId, Map<String, Object> b) {
        Authz.requireRole("ADMIN"); course(courseId);
        String title = s(b.get("title")); if (title == null || title.length() > 200) throw new IllegalArgumentException("Give the lesson a title (up to 200 characters)");
        String kind = String.valueOf(b.getOrDefault("kind", "TEXT")).toUpperCase(); if (!List.of("TEXT", "VIDEO", "FILE", "LINK").contains(kind)) throw new IllegalArgumentException("Choose the type of the lesson");
        String url = s(b.get("url")); if (List.of("VIDEO", "LINK").contains(kind)) { if (url == null || !url.matches("(?i)^https://[^\\s\"'<>]{4,480}$")) throw new IllegalArgumentException("Enter a web link that starts with https://"); } else url = null;
        String html = "TEXT".equals(kind) ? LmsHtml.clean(b.get("contentHtml") == null ? "" : b.get("contentHtml").toString()) : null;
        if ("TEXT".equals(kind) && (html == null || html.isBlank())) throw new IllegalArgumentException("Write the lesson text");
        int min = num(b.get("minSeconds"), 0, 0, 7200, "Minimum time"), sort = num(b.get("sortOrder"), 100, 0, 100000, "Order");
        Long id = b.get("id") == null || b.get("id").toString().isBlank() ? null : Long.valueOf(b.get("id").toString());
        if (id == null) {
            if (sort == 100) sort = jdbc.queryForObject("SELECT COALESCE(MAX(sort_order), 0) + 10 FROM lms_lesson WHERE course_id = ?", Integer.class, courseId);
            jdbc.update("INSERT INTO lms_lesson (course_id, sort_order, title, kind, content_html, url, min_seconds) VALUES (?,?,?,?,?,?,?)", courseId, sort, title, kind, html, url, min); id = jdbc.queryForObject("SELECT MAX(id) FROM lms_lesson WHERE course_id = ?", Long.class, courseId);
        } else {
            Map<String, Object> old = jdbc.queryForList("SELECT kind, file_path FROM lms_lesson WHERE id = ? AND course_id = ?", id, courseId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Lesson not found"));
            if ("FILE".equals(old.get("kind")) && !"FILE".equals(kind) && old.get("file_path") != null) { removeFile((String) old.get("file_path")); jdbc.update("UPDATE lms_lesson SET file_path = NULL, file_name = NULL, file_type = NULL, file_size = NULL WHERE id = ?", id); }
            jdbc.update("UPDATE lms_lesson SET title = ?, kind = ?, content_html = ?, url = ?, min_seconds = ?, sort_order = ? WHERE id = ?", title, kind, html, url, min, sort, id);
        }
        return Map.of("id", id);
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void deleteLesson(long courseId, long id) {
        Authz.requireRole("ADMIN");
        jdbc.queryForList("SELECT file_path FROM lms_lesson WHERE id = ? AND course_id = ? AND file_path IS NOT NULL", String.class, id, courseId).forEach(this::removeFile);
        jdbc.update("DELETE FROM lms_lesson WHERE id = ? AND course_id = ?", id, courseId);
    }

    /** The new order of the lessons / questions: the ids in the order wanted. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void reorder(long courseId, String what, List<?> ids) {
        Authz.requireRole("ADMIN"); String table = "lessons".equals(what) ? "lms_lesson" : "questions".equals(what) ? "lms_question" : null; if (table == null) throw new IllegalArgumentException("Unknown list");
        int n = 10; for (Object o : ids) { jdbc.update("UPDATE " + table + " SET sort_order = ? WHERE id = ? AND course_id = ?", n, Long.parseLong(String.valueOf(o)), courseId); n += 10; }
    }

    /** Attach a file (pdf, office file, picture) to a FILE lesson. The type is decided by the extension from a short list, the size is limited. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> uploadFile(long courseId, long lessonId, MultipartFile file) throws IOException {
        Authz.requireRole("ADMIN");
        Map<String, Object> l = jdbc.queryForList("SELECT kind, file_path FROM lms_lesson WHERE id = ? AND course_id = ?", lessonId, courseId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Lesson not found"));
        if (!"FILE".equals(l.get("kind"))) throw new IllegalArgumentException("Change the lesson type to File first");
        if (file == null || file.isEmpty()) throw new IllegalArgumentException("Choose a file");
        if (file.getSize() > MAX_FILE) throw new IllegalArgumentException("The file is bigger than 25 MB");
        String name = safeName(file.getOriginalFilename()); int dot = name.lastIndexOf('.'); String ext = dot < 0 ? "" : name.substring(dot + 1).toLowerCase(Locale.ROOT);
        String type = FILE_TYPES.get(ext); if (type == null) throw new IllegalArgumentException("This file type is not allowed. Use pdf, ppt, pptx, doc, docx, xls, xlsx, png, jpg, gif or webp");
        byte[] data = file.getBytes();
        if (ext.equals("pdf") && !(data.length > 4 && data[0] == '%' && data[1] == 'P' && data[2] == 'D' && data[3] == 'F')) throw new IllegalArgumentException("This is not a real pdf file");
        String path = storage.storeIn(TenantContext.getCompanyCode(), "lms/" + courseId, UUID.randomUUID().toString().replace("-", "") + "." + ext, data);
        if (l.get("file_path") != null) removeFile((String) l.get("file_path"));
        jdbc.update("UPDATE lms_lesson SET file_path = ?, file_name = ?, file_type = ?, file_size = ? WHERE id = ?", path, name, type, data.length, lessonId);
        return Map.of("fileName", name, "fileType", type, "fileSize", data.length);
    }
    private static String safeName(String original) {
        String n = original == null ? "file" : original.replace('\\', '/'); n = n.substring(n.lastIndexOf('/') + 1).replaceAll("[\\p{Cntrl}\"<>:|?*]", "_").trim();
        return n.isEmpty() ? "file" : n.length() > 150 ? n.substring(n.length() - 150) : n;
    }
    private void removeFile(String path) { try { storage.delete(TenantContext.getCompanyCode(), path); } catch (RuntimeException e) { /* already gone */ } }
    byte[] readFile(String path) throws IOException { return storage.load(TenantContext.getCompanyCode(), path); }

    // ------------------------------------------------------------------ questions
    @Transactional(transactionManager = "tenantTransactionManager")
    @SuppressWarnings("unchecked")
    public Map<String, Object> saveQuestion(long courseId, Map<String, Object> b) {
        Authz.requireRole("ADMIN"); course(courseId);
        String text = s(b.get("text")); if (text == null || text.length() > 2000) throw new IllegalArgumentException("Write the question (up to 2000 characters)");
        String type = String.valueOf(b.getOrDefault("type", "SINGLE")).toUpperCase(); if (!List.of("SINGLE", "MULTI").contains(type)) throw new IllegalArgumentException("Choose the question type");
        int marks = num(b.get("marks"), 1, 1, 100, "Marks");
        List<Map<String, Object>> opts = new ArrayList<>(); if (b.get("options") instanceof List<?> l) for (Object o : l) { Map<String, Object> m = (Map<String, Object>) o; if (s(m.get("text")) != null) opts.add(m); }
        if (opts.size() < 2) throw new IllegalArgumentException("Give at least two options"); if (opts.size() > 8) throw new IllegalArgumentException("At most 8 options");
        long right = opts.stream().filter(o -> flag(o.get("correct"), false)).count();
        if (right == 0) throw new IllegalArgumentException("Mark the right answer"); if ("SINGLE".equals(type) && right != 1) throw new IllegalArgumentException("A single-answer question has exactly one right option (use Multiple answers for more)");
        for (Map<String, Object> o : opts) if (s(o.get("text")).length() > 500) throw new IllegalArgumentException("An option is too long");
        String expl = s(b.get("explanation")); if (expl != null && expl.length() > 500) expl = expl.substring(0, 500);
        Long id = b.get("id") == null || b.get("id").toString().isBlank() ? null : Long.valueOf(b.get("id").toString());
        if (id == null) { int sort = jdbc.queryForObject("SELECT COALESCE(MAX(sort_order), 0) + 10 FROM lms_question WHERE course_id = ?", Integer.class, courseId); jdbc.update("INSERT INTO lms_question (course_id, sort_order, q_text, q_type, marks, explanation) VALUES (?,?,?,?,?,?)", courseId, sort, text, type, marks, expl); id = jdbc.queryForObject("SELECT MAX(id) FROM lms_question WHERE course_id = ?", Long.class, courseId); }
        else { if (jdbc.update("UPDATE lms_question SET q_text = ?, q_type = ?, marks = ?, explanation = ? WHERE id = ? AND course_id = ?", text, type, marks, expl, id, courseId) == 0) throw new IllegalArgumentException("Question not found"); jdbc.update("DELETE FROM lms_option WHERE question_id = ?", id); }
        int n = 10; for (Map<String, Object> o : opts) { jdbc.update("INSERT INTO lms_option (question_id, sort_order, opt_text, is_correct) VALUES (?,?,?,?)", id, n, s(o.get("text")), flag(o.get("correct"), false) ? 1 : 0); n += 10; }
        return Map.of("id", id);
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void deleteQuestion(long courseId, long id) { Authz.requireRole("ADMIN"); jdbc.update("DELETE FROM lms_question WHERE id = ? AND course_id = ?", id, courseId); }

    private Map<String, Object> course(long id) { return jdbc.queryForList("SELECT id FROM lms_course WHERE id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Course not found")); }
}
