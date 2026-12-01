package in.opt.sfa.tenant.lms;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.tenant.team.TeamScope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.*;

/**
 * The employee's side: his courses, the lessons, the test and the result. Everything is bound to the signed-in employee; the right answers never leave the server before the test is finished.
 * A lesson can be marked done only after it was open for its minimum time (measured on the server), the test opens only when every lesson is done, a test with a time limit is closed by the server clock,
 * and an attempt is counted when it starts - leaving the page does not give a free retry.
 */
@Service
public class LmsLearnerService {
    private static final ObjectMapper JSON = new ObjectMapper();
    private static final int GRACE_SECONDS = 60;

    private final JdbcTemplate jdbc;
    private final LmsAssignService assign;
    private final LmsCourseService courses;

    public LmsLearnerService(JdbcTemplate jdbc, LmsAssignService assign, LmsCourseService courses) { this.jdbc = jdbc; this.assign = assign; this.courses = courses; }

    private static String me() { String m = TeamScope.me(); if (m == null) throw new ForbiddenException("Sign in again"); return m; }

    private Map<String, Object> own(long assignmentId) {
        return jdbc.queryForList("SELECT a.*, c.title, c.category, c.description, c.pass_percent, c.max_attempts, c.time_limit_min, c.shuffle, c.certificate, c.is_active FROM lms_assignment a JOIN lms_course c ON c.id = a.course_id WHERE a.id = ? AND a.emp_id = ?", assignmentId, me()).stream().findFirst().orElseThrow(() -> new ForbiddenException("This course is not yours"));
    }
    private static boolean flag(Object o) { return Boolean.TRUE.equals(o) || (o instanceof Number n && n.intValue() == 1); }

    // ------------------------------------------------------------------ list
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> mine() {
        String me = me(); assign.applyAutoRules(me);
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT a.id, a.course_id AS courseId, c.title, c.category, c.description, a.status, a.due_date AS dueDate, a.assigned_at AS assignedAt, a.started_at AS startedAt, a.completed_at AS completedAt, a.attempts_used AS attemptsUsed, c.max_attempts AS maxAttempts, a.best_percent AS bestPercent, a.passed, c.certificate, "
                + "(SELECT COUNT(*) FROM lms_lesson l WHERE l.course_id = a.course_id) AS lessons, (SELECT COUNT(*) FROM lms_lesson_progress p WHERE p.assignment_id = a.id AND p.done_at IS NOT NULL) AS lessonsDone, "
                + "(a.due_date IS NOT NULL AND a.due_date < CURDATE() AND a.status IN ('NOT_STARTED','IN_PROGRESS')) AS overdue "
                + "FROM lms_assignment a JOIN lms_course c ON c.id = a.course_id AND c.is_active = 1 WHERE a.emp_id = ? ORDER BY FIELD(a.status,'IN_PROGRESS','NOT_STARTED','FAILED','PASSED'), c.category = 'INDUCTION' DESC, a.due_date IS NULL, a.due_date, c.title", me);
        int pending = 0, done = 0; for (Map<String, Object> r : rows) { if ("PASSED".equals(r.get("status"))) done++; else if (!"FAILED".equals(r.get("status"))) pending++; }
        return Map.of("courses", rows, "pending", pending, "completed", done);
    }

    // ------------------------------------------------------------------ one course
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> course(long assignmentId) {
        Map<String, Object> a = own(assignmentId); Map<String, Object> o = new LinkedHashMap<>();
        o.put("id", assignmentId); o.put("title", a.get("title")); o.put("category", a.get("category")); o.put("description", a.get("description")); o.put("status", a.get("status")); o.put("dueDate", a.get("due_date")); o.put("passPercent", a.get("pass_percent")); o.put("maxAttempts", a.get("max_attempts")); o.put("timeLimitMin", a.get("time_limit_min"));
        o.put("attemptsUsed", a.get("attempts_used")); o.put("bestPercent", a.get("best_percent")); o.put("passed", flag(a.get("passed"))); o.put("certificate", flag(a.get("certificate")));
        List<Map<String, Object>> ls = jdbc.queryForList("SELECT l.id, l.title, l.kind, l.min_seconds AS minSeconds, l.file_name AS fileName, p.done_at AS doneAt, p.opened_at AS openedAt FROM lms_lesson l LEFT JOIN lms_lesson_progress p ON p.lesson_id = l.id AND p.assignment_id = ? WHERE l.course_id = ? ORDER BY l.sort_order, l.id", assignmentId, a.get("course_id"));
        long done = ls.stream().filter(l -> l.get("doneAt") != null).count(); o.put("lessons", ls); o.put("lessonsDone", done);
        int questions = jdbc.queryForObject("SELECT COUNT(*) FROM lms_question WHERE course_id = ?", Integer.class, a.get("course_id")); o.put("questions", questions);
        int max = ((Number) a.get("max_attempts")).intValue(), used = ((Number) a.get("attempts_used")).intValue();
        o.put("attemptsLeft", max == 0 ? null : Math.max(0, max - used));
        o.put("canTest", questions > 0 && done == ls.size() && !flag(a.get("passed")) && (max == 0 || used < max) && !"FAILED".equals(a.get("status")) || openAttempt(assignmentId) != null);
        o.put("testBlockedReason", flag(a.get("passed")) ? "You have passed this course" : questions == 0 ? "This course has no test" : done < ls.size() ? "Finish all the lessons first" : (max > 0 && used >= max) ? "You have used all your attempts" : null);
        o.put("attempts", jdbc.queryForList("SELECT id, started_at AS startedAt, submitted_at AS submittedAt, score, total, percent, passed, time_taken_sec AS timeTakenSec FROM lms_attempt WHERE assignment_id = ? ORDER BY id DESC", assignmentId));
        return o;
    }

    // ------------------------------------------------------------------ lessons
    /** Open a lesson: remembers when it was opened (the minimum time counts from here) and returns what is needed to show it. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> openLesson(long assignmentId, long lessonId) {
        Map<String, Object> a = own(assignmentId); if (!flag(a.get("is_active"))) throw new IllegalStateException("This course is switched off");
        Map<String, Object> l = jdbc.queryForList("SELECT id, title, kind, content_html AS contentHtml, url, file_name AS fileName, file_type AS fileType, file_size AS fileSize, min_seconds AS minSeconds FROM lms_lesson WHERE id = ? AND course_id = ?", lessonId, a.get("course_id")).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Lesson not found"));
        jdbc.update("INSERT INTO lms_lesson_progress (assignment_id, lesson_id, opened_at) VALUES (?,?,NOW()) ON DUPLICATE KEY UPDATE opened_at = COALESCE(opened_at, NOW())", assignmentId, lessonId);
        jdbc.update("UPDATE lms_assignment SET status = 'IN_PROGRESS', started_at = COALESCE(started_at, NOW()) WHERE id = ? AND status = 'NOT_STARTED'", assignmentId);
        Map<String, Object> p = jdbc.queryForMap("SELECT opened_at, done_at, TIMESTAMPDIFF(SECOND, opened_at, NOW()) AS openFor FROM lms_lesson_progress WHERE assignment_id = ? AND lesson_id = ?", assignmentId, lessonId);
        Map<String, Object> o = new LinkedHashMap<>(l); o.put("done", p.get("done_at") != null); o.put("openFor", p.get("openFor"));
        return o;
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> markDone(long assignmentId, long lessonId) {
        Map<String, Object> a = own(assignmentId);
        Map<String, Object> l = jdbc.queryForList("SELECT min_seconds FROM lms_lesson WHERE id = ? AND course_id = ?", lessonId, a.get("course_id")).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Lesson not found"));
        Map<String, Object> p = jdbc.queryForList("SELECT done_at, TIMESTAMPDIFF(SECOND, opened_at, NOW()) AS openFor FROM lms_lesson_progress WHERE assignment_id = ? AND lesson_id = ? AND opened_at IS NOT NULL", assignmentId, lessonId).stream().findFirst().orElseThrow(() -> new IllegalStateException("Open the lesson first"));
        if (p.get("done_at") != null) return Map.of("done", true);
        int need = ((Number) l.get("min_seconds")).intValue(), has = ((Number) p.get("openFor")).intValue();
        if (has < need) throw new IllegalStateException("Stay on this lesson for " + (need - has) + " more seconds, then mark it done");
        jdbc.update("UPDATE lms_lesson_progress SET done_at = NOW() WHERE assignment_id = ? AND lesson_id = ?", assignmentId, lessonId);
        return Map.of("done", true);
    }

    public record FileData(String name, String type, byte[] data) { }

    /** The file of a lesson, only for an employee who has the course (or the admin). */
    public FileData lessonFile(long lessonId) throws Exception {
        Map<String, Object> l = jdbc.queryForList("SELECT course_id, file_path, file_name, file_type FROM lms_lesson WHERE id = ? AND file_path IS NOT NULL", lessonId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("File not found"));
        if (!TeamScope.isAdmin() && jdbc.queryForObject("SELECT COUNT(*) FROM lms_assignment WHERE course_id = ? AND emp_id = ?", Integer.class, l.get("course_id"), me()) == 0) throw new ForbiddenException("This file is not yours");
        return new FileData((String) l.get("file_name"), (String) l.get("file_type"), courses.readFile((String) l.get("file_path")));
    }

    // ------------------------------------------------------------------ test
    private Map<String, Object> openAttempt(long assignmentId) { return jdbc.queryForList("SELECT * FROM lms_attempt WHERE assignment_id = ? AND submitted_at IS NULL ORDER BY id DESC LIMIT 1", assignmentId).stream().findFirst().orElse(null); }

    /** Start the test (or come back to the one that is still open). The attempt is counted now. Returns the questions without the right answers. */
    @Transactional(transactionManager = "tenantTransactionManager")
    @SuppressWarnings("unchecked")
    public Map<String, Object> startTest(long assignmentId) throws Exception {
        Map<String, Object> a = own(assignmentId); long courseId = ((Number) a.get("course_id")).longValue(); int limit = ((Number) a.get("time_limit_min")).intValue();
        Map<String, Object> open = openAttempt(assignmentId);
        if (open != null && limit > 0 && secondsSince(open.get("started_at")) > limit * 60 + GRACE_SECONDS) { closeLate(assignmentId, open, a); open = null; }   // the time of that attempt is over: it counts as failed
        if (open == null) {
            if (flag(a.get("passed"))) throw new IllegalStateException("You have already passed this course");
            int max = ((Number) a.get("max_attempts")).intValue(), used = ((Number) jdbc.queryForObject("SELECT attempts_used FROM lms_assignment WHERE id = ?", Integer.class, assignmentId)).intValue();
            if (max > 0 && used >= max) throw new IllegalStateException("You have used all your attempts");
            int lessons = jdbc.queryForObject("SELECT COUNT(*) FROM lms_lesson WHERE course_id = ?", Integer.class, courseId), done = jdbc.queryForObject("SELECT COUNT(*) FROM lms_lesson_progress WHERE assignment_id = ? AND done_at IS NOT NULL", Integer.class, assignmentId);
            if (done < lessons) throw new IllegalStateException("Finish all the lessons before the test");
            List<Long> qids = jdbc.queryForList("SELECT id FROM lms_question WHERE course_id = ? ORDER BY sort_order, id", Long.class, courseId); if (qids.isEmpty()) throw new IllegalStateException("This course has no test");
            if (flag(a.get("shuffle"))) Collections.shuffle(qids);
            jdbc.update("INSERT INTO lms_attempt (assignment_id, question_ids) VALUES (?,?)", assignmentId, JSON.writeValueAsString(qids));
            jdbc.update("UPDATE lms_assignment SET attempts_used = attempts_used + 1, status = 'IN_PROGRESS', started_at = COALESCE(started_at, NOW()) WHERE id = ?", assignmentId);
            open = openAttempt(assignmentId);
        }
        List<Long> qids = JSON.readValue((String) open.get("question_ids"), new TypeReference<List<Long>>() { });
        List<Map<String, Object>> qs = new ArrayList<>();
        for (Long qid : qids) {
            Map<String, Object> q = jdbc.queryForMap("SELECT id, q_text AS text, q_type AS type, marks FROM lms_question WHERE id = ?", qid); List<Map<String, Object>> opts = jdbc.queryForList("SELECT id, opt_text AS text FROM lms_option WHERE question_id = ? ORDER BY sort_order, id", qid);   // no is_correct
            if (flag(a.get("shuffle"))) Collections.shuffle(opts); Map<String, Object> m = new LinkedHashMap<>(q); m.put("options", opts); qs.add(m);
        }
        long left = limit > 0 ? Math.max(0, limit * 60L - secondsSince(open.get("started_at"))) : -1;
        return Map.of("attemptId", open.get("id"), "questions", qs, "secondsLeft", left, "timeLimitMin", limit);
    }

    private long secondsSince(Object ts) { return jdbc.queryForObject("SELECT TIMESTAMPDIFF(SECOND, ?, NOW())", Long.class, ts); }

    private void closeLate(long assignmentId, Map<String, Object> attempt, Map<String, Object> a) {
        jdbc.update("UPDATE lms_attempt SET submitted_at = NOW(), score = 0, total = (SELECT COALESCE(SUM(marks),0) FROM lms_question WHERE course_id = ?), percent = 0, passed = 0, time_taken_sec = TIMESTAMPDIFF(SECOND, started_at, NOW()), review_json = '[]' WHERE id = ?", a.get("course_id"), attempt.get("id"));
        finishAssignment(assignmentId, a, BigDecimal.ZERO, false);
    }

    private void finishAssignment(long assignmentId, Map<String, Object> a, BigDecimal percent, boolean passed) {
        int used = jdbc.queryForObject("SELECT attempts_used FROM lms_assignment WHERE id = ?", Integer.class, assignmentId);
        String status = LmsGrader.statusAfter(passed, used, ((Number) a.get("max_attempts")).intValue());
        jdbc.update("UPDATE lms_assignment SET last_percent = ?, best_percent = GREATEST(COALESCE(best_percent, 0), ?), passed = ?, status = ?, completed_at = CASE WHEN ? IN ('PASSED','FAILED') THEN NOW() ELSE completed_at END WHERE id = ?", percent, percent, passed ? 1 : 0, status, status, assignmentId);
    }

    /** answers: { questionId: [optionId, ...] }. Marked on the server; the result tells right / wrong, and the right answers only when the course is finished (passed or no attempt left). */
    @Transactional(transactionManager = "tenantTransactionManager")
    @SuppressWarnings("unchecked")
    public Map<String, Object> submit(long assignmentId, long attemptId, Map<String, Object> answersRaw) throws Exception {
        Map<String, Object> a = own(assignmentId);
        Map<String, Object> at = jdbc.queryForList("SELECT * FROM lms_attempt WHERE id = ? AND assignment_id = ?", attemptId, assignmentId).stream().findFirst().orElseThrow(() -> new ForbiddenException("This test is not yours"));
        if (at.get("submitted_at") != null) throw new IllegalStateException("This test was already submitted");
        int limit = ((Number) a.get("time_limit_min")).intValue(); long took = secondsSince(at.get("started_at"));
        if (limit > 0 && took > limit * 60L + GRACE_SECONDS) { closeLate(assignmentId, at, a); throw new IllegalStateException("The time of this test is over - it is counted as failed"); }
        List<Long> qids = JSON.readValue((String) at.get("question_ids"), new TypeReference<List<Long>>() { });
        List<LmsGrader.Question> qs = new ArrayList<>(); Map<Long, Set<Long>> opts = new HashMap<>();
        for (Long qid : qids) {
            Map<String, Object> q = jdbc.queryForMap("SELECT q_type, marks FROM lms_question WHERE id = ?", qid); Set<Long> correct = new HashSet<>(), all = new HashSet<>();
            for (Map<String, Object> o : jdbc.queryForList("SELECT id, is_correct FROM lms_option WHERE question_id = ?", qid)) { all.add(((Number) o.get("id")).longValue()); if (flag(o.get("is_correct"))) correct.add(((Number) o.get("id")).longValue()); }
            qs.add(new LmsGrader.Question(qid, (String) q.get("q_type"), ((Number) q.get("marks")).intValue(), correct)); opts.put(qid, all);
        }
        Map<Long, Set<Long>> given = new HashMap<>();   // only options that belong to that question count
        if (answersRaw != null) for (Map.Entry<String, Object> e : answersRaw.entrySet()) { long qid; try { qid = Long.parseLong(e.getKey()); } catch (NumberFormatException ex) { continue; } if (!opts.containsKey(qid) || !(e.getValue() instanceof List<?> l)) continue; Set<Long> s = new HashSet<>(); for (Object v : l) { long oid = Long.parseLong(String.valueOf(v)); if (opts.get(qid).contains(oid)) s.add(oid); } given.put(qid, s); }
        LmsGrader.Result r = LmsGrader.grade(qs, given, ((Number) a.get("pass_percent")).intValue());
        jdbc.update("UPDATE lms_attempt SET submitted_at = NOW(), score = ?, total = ?, percent = ?, passed = ?, time_taken_sec = ?, answers_json = ?, review_json = ? WHERE id = ?", r.score(), r.total(), r.percent(), r.passed() ? 1 : 0, took, JSON.writeValueAsString(given), JSON.writeValueAsString(r.lines()), attemptId);
        finishAssignment(assignmentId, a, r.percent(), r.passed());
        return result(assignmentId, attemptId);
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> result(long assignmentId, long attemptId) throws Exception {
        Map<String, Object> a = own(assignmentId);
        Map<String, Object> at = jdbc.queryForList("SELECT * FROM lms_attempt WHERE id = ? AND assignment_id = ? AND submitted_at IS NOT NULL", attemptId, assignmentId).stream().findFirst().orElseThrow(() -> new ForbiddenException("This result is not yours"));
        String status = (String) jdbc.queryForObject("SELECT status FROM lms_assignment WHERE id = ?", String.class, assignmentId); boolean finished = List.of("PASSED", "FAILED").contains(status);
        Map<String, Object> o = new LinkedHashMap<>(); o.put("attemptId", attemptId); o.put("score", at.get("score")); o.put("total", at.get("total")); o.put("percent", at.get("percent")); o.put("passed", flag(at.get("passed"))); o.put("passPercent", a.get("pass_percent")); o.put("timeTakenSec", at.get("time_taken_sec")); o.put("status", status);
        int max = ((Number) a.get("max_attempts")).intValue(), used = ((Number) jdbc.queryForObject("SELECT attempts_used FROM lms_assignment WHERE id = ?", Integer.class, assignmentId)).intValue(); o.put("attemptsLeft", max == 0 ? null : Math.max(0, max - used));
        o.put("review", review(at, finished)); return o;
    }

    /** Per question: the text, what was chosen, right / wrong; the right answers and the explanation only when {@code showAnswers}. */
    @SuppressWarnings("unchecked")
    List<Map<String, Object>> review(Map<String, Object> at, boolean showAnswers) throws Exception {
        List<Map<String, Object>> out = new ArrayList<>(); if (at.get("review_json") == null || at.get("answers_json") == null) return out;
        Map<String, Object> given = JSON.readValue((String) at.get("answers_json"), new TypeReference<Map<String, Object>>() { });
        for (Map<String, Object> line : JSON.readValue((String) at.get("review_json"), new TypeReference<List<Map<String, Object>>>() { })) {
            long qid = ((Number) line.get("questionId")).longValue(); Map<String, Object> q = jdbc.queryForList("SELECT q_text, q_type, explanation FROM lms_question WHERE id = ?", qid).stream().findFirst().orElse(null); if (q == null) continue;
            Set<Long> chosen = new HashSet<>(); Object g = given.get(String.valueOf(qid)); if (g instanceof List<?> l) for (Object v : l) chosen.add(Long.parseLong(String.valueOf(v)));
            List<Map<String, Object>> os = new ArrayList<>(); for (Map<String, Object> o : jdbc.queryForList("SELECT id, opt_text, is_correct FROM lms_option WHERE question_id = ? ORDER BY sort_order, id", qid)) { Map<String, Object> m = new LinkedHashMap<>(); m.put("text", o.get("opt_text")); m.put("chosen", chosen.contains(((Number) o.get("id")).longValue())); if (showAnswers) m.put("correct", flag(o.get("is_correct"))); os.add(m); }
            Map<String, Object> m = new LinkedHashMap<>(); m.put("text", q.get("q_text")); m.put("type", q.get("q_type")); m.put("right", line.get("right")); m.put("marks", line.get("marks")); m.put("got", line.get("got")); m.put("options", os); if (showAnswers) m.put("explanation", q.get("explanation")); out.add(m);
        }
        return out;
    }

    // ------------------------------------------------------------------ certificate
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> certificate(long assignmentId) {
        Map<String, Object> a = own(assignmentId); if (!flag(a.get("passed")) || !flag(a.get("certificate"))) throw new IllegalStateException("The certificate is available after you pass the course");
        Map<String, Object> e = jdbc.queryForMap("SELECT emp_name, emp_code FROM emp_detail WHERE emp_id = ?", me());
        return Map.of("name", e.get("emp_name"), "code", e.get("emp_code"), "course", a.get("title"), "category", a.get("category"), "completedAt", a.get("completed_at"), "percent", a.get("best_percent"), "number", "CERT-" + a.get("course_id") + "-" + assignmentId);
    }
}
