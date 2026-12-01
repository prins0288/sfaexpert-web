package in.opt.sfa.tenant.lms;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.security.UserContext;
import in.opt.sfa.storage.FileStorageService;
import in.opt.sfa.tenant.team.TeamScope;
import org.junit.jupiter.api.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.jdbc.datasource.init.ScriptUtils;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Assignment by division / state / HQ / designation / users, manager scope, the "every new joiner" rule, the lessons -> test -> result flow, attempts and the time limit - against a real MySQL scratch schema (created and dropped here).
 * Skipped when no MySQL is reachable: SFA_TEST_DB_URL (default jdbc:mysql://localhost:3306/), SFA_TEST_DB_USER (root), SFA_TEST_DB_PASSWORD.
 */
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class LmsDbTest {
    static final String URL = System.getenv().getOrDefault("SFA_TEST_DB_URL", "jdbc:mysql://localhost:3306/"), USER = System.getenv().getOrDefault("SFA_TEST_DB_USER", "root"), PASS = System.getenv().getOrDefault("SFA_TEST_DB_PASSWORD", "");
    static String schema; static JdbcTemplate jdbc; static TeamScope scope; static LmsCourseService courses; static LmsAssignService assign; static LmsLearnerService learner;
    static Set<String> managerTeam = Set.of("E2", "E3");   // what the mocked TeamScope allows a MANAGER to reach (E1 = the manager himself)
    static long course;

    @BeforeAll static void up() throws Exception {
        try (Connection c = DriverManager.getConnection(URL, USER, PASS)) { schema = "sfa_lmstest_" + System.currentTimeMillis(); c.createStatement().execute("CREATE DATABASE " + schema + " CHARACTER SET utf8mb4"); }
        catch (Exception e) { Assumptions.abort("No MySQL for the DB tests: " + e.getMessage()); }
        DriverManagerDataSource ds = new DriverManagerDataSource(URL + schema + "?useSSL=false&allowPublicKeyRetrieval=true", USER, PASS); jdbc = new JdbcTemplate(ds);
        String all = Files.readString(Path.of("src/main/resources/sql/138_lms.sql")); String block = all.substring(all.indexOf("USE acme_db;") + 12, all.indexOf("USE globex_db;")).replace("\r", "");
        try (Connection c = ds.getConnection()) {
            ScriptUtils.executeSqlScript(c, new org.springframework.core.io.ByteArrayResource(block.getBytes(StandardCharsets.UTF_8)));
            c.createStatement().execute("CREATE TABLE emp_detail (emp_id VARCHAR(40) PRIMARY KEY, emp_code VARCHAR(20), emp_name VARCHAR(80), division_id BIGINT NULL, state_id BIGINT NULL, hq_id BIGINT NULL, designation INT NULL, manager_id VARCHAR(40) NULL, date_of_joining DATE NULL, last_working_date DATE NULL, is_active TINYINT DEFAULT 1, is_vacant TINYINT DEFAULT 0, official_email VARCHAR(100) NULL)");
            c.createStatement().execute("CREATE TABLE division_master (oid BIGINT PRIMARY KEY, division_code VARCHAR(30), division_name VARCHAR(120), status CHAR(1) DEFAULT 'Y')"); c.createStatement().execute("INSERT INTO division_master (oid, division_code, division_name) VALUES (1,'D1','Div 1'),(2,'D2','Div 2'),(3,'D3','Div 3')");
            c.createStatement().execute("CREATE TABLE state_master (oid BIGINT PRIMARY KEY, state_name VARCHAR(80))"); c.createStatement().execute("INSERT INTO state_master VALUES (10,'State 10'),(20,'State 20')");
            c.createStatement().execute("CREATE TABLE hq_master (oid BIGINT PRIMARY KEY, hq_name VARCHAR(80))"); c.createStatement().execute("INSERT INTO hq_master VALUES (100,'HQ 100'),(200,'HQ 200'),(300,'HQ 300')");
            c.createStatement().execute("CREATE TABLE designation_master (id INT PRIMARY KEY, designation VARCHAR(50), hierarchy_level INT)"); c.createStatement().execute("INSERT INTO designation_master VALUES (1,'MR',10),(2,'ABM',15)");
        }
        scope = new TeamScope(null, null, null) {   // admin: everyone; manager: his team only (the real class reads the employee tree)
            @Override public <T> List<T> filter(Scope sc, Collection<T> rows, java.util.function.Function<T, String> ownerOf) { if (!"MANAGER".equals(UserContext.role())) return List.copyOf(rows); List<T> out = new ArrayList<>(); for (T r : rows) if (managerTeam.contains(ownerOf.apply(r))) out.add(r); return out; }
            @Override public void require(Scope sc, String owner, String message) { if ("MANAGER".equals(UserContext.role()) && !managerTeam.contains(owner)) throw new ForbiddenException(message); }
        };
        courses = new LmsCourseService(jdbc, new FileStorageService(Files.createTempDirectory("lmstest").toString())); assign = new LmsAssignService(jdbc, scope); learner = new LmsLearnerService(jdbc, assign, courses);
        emp("E1", "Boss", 1L, 10L, 100L, 2, null, null); emp("E2", "Asha", 1L, 10L, 100L, 1, "E1", "2026-01-10"); emp("E3", "Ravi", 2L, 10L, 200L, 1, "E1", "2026-01-10"); emp("E4", "Meena", 2L, 20L, 300L, 1, "E5", "2026-01-10"); emp("E5", "Other mgr", 3L, 20L, 300L, 2, null, null);
    }
    @AfterAll static void down() throws Exception { if (schema != null) try (Connection c = DriverManager.getConnection(URL, USER, PASS)) { c.createStatement().execute("DROP DATABASE " + schema); } UserContext.clear(); }
    @AfterEach void clear() { UserContext.clear(); }

    static void emp(String id, String name, Long div, Long st, Long hq, Integer des, String mgr, String doj) { jdbc.update("INSERT INTO emp_detail (emp_id, emp_code, emp_name, division_id, state_id, hq_id, designation, manager_id, date_of_joining) VALUES (?,?,?,?,?,?,?,?,?)", id, id, name, div, st, hq, des, mgr, doj); }
    static void as(String emp, String role) { UserContext.set(new UserContext.CurrentUser(emp, role, emp, "t", null, null)); }
    static Map<String, Object> req(Object... kv) { Map<String, Object> m = new HashMap<>(); for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i + 1]); return m; }
    static long aid(String emp) { return jdbc.queryForObject("SELECT id FROM lms_assignment WHERE course_id = ? AND emp_id = ?", Long.class, course, emp); }

    // ------------------------------------------------------------------ course content
    @Test @Order(1) void makeACourseWithLessonsAndAGradedTest() {
        as("E5", "ADMIN");
        course = ((Number) courses.save(req("title", "Induction", "category", "INDUCTION", "passPercent", 60, "maxAttempts", 2, "timeLimitMin", 0, "dueDays", 7, "shuffle", false)).get("id")).longValue();
        courses.saveLesson(course, req("title", "Welcome", "kind", "TEXT", "contentHtml", "<p>Hi<script>x()</script></p>", "minSeconds", 0));
        courses.saveLesson(course, req("title", "Video", "kind", "VIDEO", "url", "https://www.youtube.com/watch?v=abc", "minSeconds", 30));
        courses.saveQuestion(course, req("text", "Q1", "type", "SINGLE", "marks", 1, "options", List.of(req("text", "right", "correct", true), req("text", "wrong"))));
        courses.saveQuestion(course, req("text", "Q2", "type", "MULTI", "marks", 2, "options", List.of(req("text", "a", "correct", true), req("text", "b", "correct", true), req("text", "c"))));
        assertEquals(2, ((List<?>) courses.get(course).get("lessons")).size());
        assertFalse(String.valueOf(courses.get(course).get("lessons")).contains("script"));   // the lesson HTML is cleaned
        assertThrows(IllegalArgumentException.class, () -> courses.saveLesson(course, req("title", "x", "kind", "LINK", "url", "javascript:alert(1)")));
        assertThrows(IllegalArgumentException.class, () -> courses.saveQuestion(course, req("text", "no right answer", "options", List.of(req("text", "a"), req("text", "b")))));
        assertThrows(IllegalArgumentException.class, () -> courses.saveQuestion(course, req("text", "two right in single", "type", "SINGLE", "options", List.of(req("text", "a", "correct", true), req("text", "b", "correct", true)))));
    }

    @Test @Order(2) void onlyTheAdminMakesCourses() { as("E2", "USER"); assertThrows(ForbiddenException.class, () -> courses.save(req("title", "x"))); as("E1", "MANAGER"); assertThrows(ForbiddenException.class, () -> courses.save(req("title", "x"))); }

    // ------------------------------------------------------------------ who gets it
    @Test @Order(4) void adminAssignsByAnyMix() {
        as("E5", "ADMIN");
        assertEquals(1, ((Number) assign.preview(req("courseId", course, "divisions", List.of(1), "designations", List.of(1))).get("count")).intValue());       // E2
        assertEquals(3, ((Number) assign.preview(req("courseId", course, "designations", List.of(1))).get("count")).intValue());                                       // E2, E3, E4
        assertEquals(2, ((Number) assign.preview(req("courseId", course, "states", List.of(10))).get("count")).intValue() - 1);                                        // E1, E2, E3 -> 3 -1 = 2
        assertEquals(2, ((Number) assign.preview(req("courseId", course, "hqs", List.of(100, 200))).get("count")).intValue() - 1);                                      // E1, E2, E3
        assertEquals(1, ((Number) assign.preview(req("courseId", course, "emps", List.of("E4"))).get("count")).intValue());
        assertEquals(0, ((Number) assign.preview(req("courseId", course, "divisions", List.of(3), "designations", List.of(1))).get("count")).intValue());              // nobody
        assertEquals(5, ((Number) assign.preview(req("courseId", course)).get("count")).intValue());                                                                      // blank = everyone
    }

    @Test @Order(5) void aManagerReachesOnlyHisTeamAndCannotSetAnAutoRule() {
        as("E1", "MANAGER");
        assertEquals(2, ((Number) assign.preview(req("courseId", course)).get("count")).intValue());                                   // blank = his team (E2, E3)
        assertEquals(1, ((Number) assign.preview(req("courseId", course, "designations", List.of(1))).get("count")).intValue() - 1);    // E4 is not his: 2 -> E2, E3
        assertThrows(ForbiddenException.class, () -> assign.assign(req("courseId", course, "autoNew", true)));
        Map<String, Object> r = assign.assign(req("courseId", course, "dueDays", 5));
        assertEquals(2, r.get("assigned")); assertEquals(0, jdbc.queryForObject("SELECT COUNT(*) FROM lms_assignment WHERE emp_id = 'E4'", Integer.class));
        assertEquals(java.time.LocalDate.now().plusDays(5), jdbc.queryForObject("SELECT due_date FROM lms_assignment WHERE emp_id = 'E2'", java.sql.Date.class).toLocalDate());
        as("E2", "USER"); assertThrows(ForbiddenException.class, () -> assign.assign(req("courseId", course)));
    }

    @Test @Order(6) void givingAgainNeverDoublesAnAssignment() {
        as("E5", "ADMIN"); Map<String, Object> r = assign.assign(req("courseId", course, "designations", List.of(1)));
        assertEquals(1, r.get("assigned")); assertEquals(2, r.get("alreadyHad"));   // E4 is new; E2 and E3 already had it
        assertEquals(3, jdbc.queryForObject("SELECT COUNT(*) FROM lms_assignment WHERE course_id = ?", Integer.class, course));
    }

    @Test @Order(7) void everyNewJoinerRule() {
        as("E5", "ADMIN"); assign.assign(req("courseId", course, "designations", List.of(1), "autoNew", true, "effectiveFrom", java.time.LocalDate.now().toString()));
        emp("N1", "New joiner", 1L, 10L, 100L, 1, "E1", java.time.LocalDate.now().toString()); emp("N2", "Old hand", 1L, 10L, 100L, 1, "E1", "2020-01-01"); emp("N3", "Wrong designation", 1L, 10L, 100L, 2, "E1", java.time.LocalDate.now().toString());
        for (String e : List.of("N1", "N2", "N3")) assign.applyAutoRules(e);
        assertEquals(1, jdbc.queryForObject("SELECT COUNT(*) FROM lms_assignment WHERE emp_id = 'N1'", Integer.class));   // joined on / after the date and matches
        assertEquals(0, jdbc.queryForObject("SELECT COUNT(*) FROM lms_assignment WHERE emp_id IN ('N2','N3')", Integer.class));
        assign.applyAutoRules("N1"); assertEquals(1, jdbc.queryForObject("SELECT COUNT(*) FROM lms_assignment WHERE emp_id = 'N1'", Integer.class));   // not twice
        jdbc.update("UPDATE lms_rule SET is_active = 0"); emp("N4", "After stop", 1L, 10L, 100L, 1, "E1", java.time.LocalDate.now().toString()); assign.applyAutoRules("N4");
        assertEquals(0, jdbc.queryForObject("SELECT COUNT(*) FROM lms_assignment WHERE emp_id = 'N4'", Integer.class));  // a stopped rule gives nothing
    }

    // ------------------------------------------------------------------ the employee
    @Test @Order(8) void lessonsFirstThenTheTestAndTheAttemptIsCountedWhenItStarts() throws Exception {
        long a = aid("E2"); as("E2", "USER"); List<Map<String, Object>> ls = jdbc.queryForList("SELECT id, min_seconds FROM lms_lesson WHERE course_id = ? ORDER BY sort_order, id", course); long l1 = ((Number) ls.get(0).get("id")).longValue(), l2 = ((Number) ls.get(1).get("id")).longValue();
        assertThrows(IllegalStateException.class, () -> learner.startTest(a));                       // lessons not done
        assertThrows(IllegalStateException.class, () -> learner.markDone(a, l1));                    // not opened yet
        learner.openLesson(a, l1); learner.markDone(a, l1);
        learner.openLesson(a, l2); assertThrows(IllegalStateException.class, () -> learner.markDone(a, l2));   // 30 seconds not over
        jdbc.update("UPDATE lms_lesson_progress SET opened_at = NOW() - INTERVAL 60 SECOND WHERE assignment_id = ? AND lesson_id = ?", a, l2); learner.markDone(a, l2);
        Map<String, Object> t = learner.startTest(a); assertEquals(2, ((List<?>) t.get("questions")).size()); assertFalse(String.valueOf(t).toLowerCase().contains("correct"));   // no right answers in the paper
        assertEquals(t.get("attemptId"), learner.startTest(a).get("attemptId"));                      // the open attempt is resumed, not a new one
        assertEquals(1, jdbc.queryForObject("SELECT attempts_used FROM lms_assignment WHERE id = ?", Integer.class, a));
    }

    @Test @Order(9) void wrongThenRightPassesAndAnotherUserCannotTouchIt() throws Exception {
        long a = aid("E2"); as("E2", "USER"); long attempt = jdbc.queryForObject("SELECT MAX(id) FROM lms_attempt WHERE assignment_id = ?", Long.class, a);
        as("E3", "USER"); assertThrows(ForbiddenException.class, () -> learner.submit(a, attempt, Map.of())); assertThrows(ForbiddenException.class, () -> learner.course(a));
        as("E2", "USER"); Map<String, Object> r1 = learner.submit(a, attempt, Map.of());              // nothing answered
        assertEquals(false, r1.get("passed")); assertEquals("IN_PROGRESS", r1.get("status")); assertThrows(IllegalStateException.class, () -> learner.submit(a, attempt, Map.of()));
        Map<String, Object> t2 = learner.startTest(a); long at2 = ((Number) t2.get("attemptId")).longValue(); Map<String, Object> answers = new HashMap<>();
        for (Map<String, Object> q : jdbc.queryForList("SELECT id FROM lms_question WHERE course_id = ?", course)) answers.put(String.valueOf(q.get("id")), jdbc.queryForList("SELECT id FROM lms_option WHERE question_id = ? AND is_correct = 1", Long.class, q.get("id")));
        Map<String, Object> r2 = learner.submit(a, at2, answers); assertEquals(true, r2.get("passed")); assertEquals("PASSED", r2.get("status"));
        assertThrows(IllegalStateException.class, () -> learner.startTest(a));                        // passed: no more tests
        assertEquals("PASSED", jdbc.queryForObject("SELECT status FROM lms_assignment WHERE id = ?", String.class, a));
    }

    @Test @Order(10) void attemptsRunOutAndTheCourseFails() throws Exception {
        long a = aid("E3"); as("E3", "USER"); for (long l : jdbc.queryForList("SELECT id FROM lms_lesson WHERE course_id = ?", Long.class, course)) { learner.openLesson(a, l); jdbc.update("UPDATE lms_lesson_progress SET opened_at = NOW() - INTERVAL 99 SECOND WHERE assignment_id = ? AND lesson_id = ?", a, l); learner.markDone(a, l); }
        for (int i = 0; i < 2; i++) { long at = ((Number) learner.startTest(a).get("attemptId")).longValue(); learner.submit(a, at, Map.of()); }
        assertEquals("FAILED", jdbc.queryForObject("SELECT status FROM lms_assignment WHERE id = ?", String.class, a));
        assertThrows(IllegalStateException.class, () -> learner.startTest(a));                        // max attempts (2) used
    }

    @Test @Order(11) void aTestWithATimeLimitIsClosedByTheServerClock() throws Exception {
        as("E5", "ADMIN"); long timed = ((Number) courses.save(req("title", "Timed", "category", "TRAINING", "passPercent", 50, "maxAttempts", 3, "timeLimitMin", 1)).get("id")).longValue();
        courses.saveQuestion(timed, req("text", "T1", "options", List.of(req("text", "x", "correct", true), req("text", "y")))); assign.assign(req("courseId", timed, "emps", List.of("E4")));
        long a = jdbc.queryForObject("SELECT id FROM lms_assignment WHERE course_id = ? AND emp_id = 'E4'", Long.class, timed); as("E4", "USER");
        long at = ((Number) learner.startTest(a).get("attemptId")).longValue(); jdbc.update("UPDATE lms_attempt SET started_at = NOW() - INTERVAL 10 MINUTE WHERE id = ?", at);
        Map<String, Object> q = jdbc.queryForMap("SELECT id FROM lms_question WHERE course_id = ?", timed);
        assertThrows(IllegalStateException.class, () -> learner.submit(a, at, Map.of(String.valueOf(q.get("id")), jdbc.queryForList("SELECT id FROM lms_option WHERE question_id = ? AND is_correct = 1", Long.class, q.get("id")))));   // too late, even with the right answer
        assertEquals(0, jdbc.queryForObject("SELECT passed FROM lms_attempt WHERE id = ?", Integer.class, at)); assertEquals(1, jdbc.queryForObject("SELECT attempts_used FROM lms_assignment WHERE id = ?", Integer.class, a));
    }

    @Test @Order(12) void aCourseThatWasGivenCannotBeDeleted() { as("E5", "ADMIN"); assertThrows(IllegalStateException.class, () -> courses.delete(course)); }
}
