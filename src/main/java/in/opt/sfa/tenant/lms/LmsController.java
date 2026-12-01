package in.opt.sfa.tenant.lms;

import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/** LMS / induction: /api/lms/admin (courses), /api/lms/assign (giving), /api/lms/my (the employee), /api/lms/results (admin + managers). */
@RestController
@RequestMapping("/api/lms")
public class LmsController {
    private final LmsCourseService courses;
    private final LmsAssignService assign;
    private final LmsLearnerService learner;
    private final LmsResultService results;

    public LmsController(LmsCourseService courses, LmsAssignService assign, LmsLearnerService learner, LmsResultService results) { this.courses = courses; this.assign = assign; this.learner = learner; this.results = results; }

    // ---- courses (admin)
    @GetMapping("/courses") public List<Map<String, Object>> list(@RequestParam(defaultValue = "false") boolean activeOnly) { return courses.list(activeOnly); }
    @GetMapping("/courses/{id}") public Map<String, Object> course(@PathVariable long id) { return courses.get(id); }
    @PostMapping("/courses") public Map<String, Object> save(@RequestBody Map<String, Object> b) { return courses.save(b); }
    @PostMapping("/courses/{id}/delete") public Map<String, Object> delete(@PathVariable long id) { courses.delete(id); return Map.of("deleted", true); }
    @PostMapping("/courses/{id}/lessons") public Map<String, Object> saveLesson(@PathVariable long id, @RequestBody Map<String, Object> b) { return courses.saveLesson(id, b); }
    @PostMapping("/courses/{id}/lessons/{lid}/delete") public Map<String, Object> deleteLesson(@PathVariable long id, @PathVariable long lid) { courses.deleteLesson(id, lid); return Map.of("deleted", true); }
    @PostMapping(value = "/courses/{id}/lessons/{lid}/file", consumes = MediaType.MULTIPART_FORM_DATA_VALUE) public Map<String, Object> uploadFile(@PathVariable long id, @PathVariable long lid, @RequestParam("file") MultipartFile file) throws Exception { return courses.uploadFile(id, lid, file); }
    @PostMapping("/courses/{id}/order/{what}") public Map<String, Object> order(@PathVariable long id, @PathVariable String what, @RequestBody Map<String, Object> b) { courses.reorder(id, what, (List<?>) b.get("ids")); return Map.of("saved", true); }
    @PostMapping("/courses/{id}/questions") public Map<String, Object> saveQuestion(@PathVariable long id, @RequestBody Map<String, Object> b) { return courses.saveQuestion(id, b); }
    @PostMapping("/courses/{id}/questions/{qid}/delete") public Map<String, Object> deleteQuestion(@PathVariable long id, @PathVariable long qid) { courses.deleteQuestion(id, qid); return Map.of("deleted", true); }

    // ---- assign (admin + managers)
    @GetMapping("/assign/filters") public Map<String, Object> filters() { return assign.filters(); }
    @PostMapping("/assign/preview") public Map<String, Object> preview(@RequestBody Map<String, Object> b) { return assign.preview(b); }
    @PostMapping("/assign") public Map<String, Object> give(@RequestBody Map<String, Object> b) { return assign.assign(b); }
    @GetMapping("/assign/rules") public List<Map<String, Object>> rules(@RequestParam(required = false) Long courseId) { return assign.rules(courseId); }
    @PostMapping("/assign/rules/{id}/stop") public Map<String, Object> stop(@PathVariable long id) { assign.stopRule(id); return Map.of("stopped", true); }
    @PostMapping("/assign/{id}/remove") public Map<String, Object> unassign(@PathVariable long id) { assign.unassign(id); return Map.of("removed", true); }

    // ---- the employee
    @GetMapping("/my") public Map<String, Object> mine() { return learner.mine(); }
    @GetMapping("/my/{aid}") public Map<String, Object> myCourse(@PathVariable long aid) { return learner.course(aid); }
    @PostMapping("/my/{aid}/lessons/{lid}/open") public Map<String, Object> open(@PathVariable long aid, @PathVariable long lid) { return learner.openLesson(aid, lid); }
    @PostMapping("/my/{aid}/lessons/{lid}/done") public Map<String, Object> done(@PathVariable long aid, @PathVariable long lid) { return learner.markDone(aid, lid); }
    @PostMapping("/my/{aid}/test/start") public Map<String, Object> start(@PathVariable long aid) throws Exception { return learner.startTest(aid); }
    @PostMapping("/my/{aid}/test/{tid}/submit") @SuppressWarnings("unchecked") public Map<String, Object> submit(@PathVariable long aid, @PathVariable long tid, @RequestBody Map<String, Object> b) throws Exception { return learner.submit(aid, tid, (Map<String, Object>) b.get("answers")); }
    @GetMapping("/my/{aid}/test/{tid}/result") public Map<String, Object> result(@PathVariable long aid, @PathVariable long tid) throws Exception { return learner.result(aid, tid); }
    @GetMapping("/my/{aid}/certificate") public Map<String, Object> certificate(@PathVariable long aid) { return learner.certificate(aid); }

    @GetMapping("/lessons/{lid}/file")
    public ResponseEntity<byte[]> file(@PathVariable long lid) throws Exception {
        LmsLearnerService.FileData f = learner.lessonFile(lid); boolean inline = f.type().equals("application/pdf") || f.type().startsWith("image/");
        return ResponseEntity.ok().contentType(MediaType.parseMediaType(f.type())).header("X-Content-Type-Options", "nosniff")
                .header(HttpHeaders.CONTENT_DISPOSITION, (inline ? ContentDisposition.inline() : ContentDisposition.attachment()).filename(f.name(), StandardCharsets.UTF_8).build().toString()).body(f.data());
    }

    // ---- results (admin + managers)
    @GetMapping("/results") public Map<String, Object> results(@RequestParam Map<String, String> q) { return results.results(q); }
    @GetMapping("/results/{id}") public Map<String, Object> detail(@PathVariable long id) throws Exception { return results.detail(id); }
    @PostMapping("/results/remind") public Map<String, Object> remind(@RequestBody Map<String, Object> b) { return results.remind((List<?>) b.get("ids")); }
}
