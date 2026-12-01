package in.opt.sfa.tenant.edetail;

import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

/** E-detailing: /api/edetail/admin (presentations, slides, settings, who may use what), /api/edetail/my (show to a client), /api/edetail/report (admin + managers). */
@RestController
@RequestMapping("/api/edetail")
public class EdetailController {
    private final EdetailAdminService admin;
    private final EdetailPlayService play;
    private final EdetailReportService report;
    private final EdetailPlanService plans;

    public EdetailController(EdetailAdminService admin, EdetailPlayService play, EdetailReportService report, EdetailPlanService plans) { this.admin = admin; this.play = play; this.report = report; this.plans = plans; }

    // ---- plans of the MR
    @GetMapping("/my/plan-options") public List<Map<String, Object>> planOptions() { return plans.options(); }
    @GetMapping("/my/plans") public List<Map<String, Object>> myPlans(@RequestParam(required = false) String status, @RequestParam(required = false) String clientKind, @RequestParam(required = false) String clientId) { return plans.list(status, clientKind, clientId); }
    @PostMapping("/my/plans") public Map<String, Object> savePlan(@RequestBody Map<String, Object> b) { return plans.save(b); }
    @PostMapping("/my/plans/{id}/delete") public Map<String, Object> deletePlan(@PathVariable long id) { plans.delete(id); return Map.of("deleted", true); }

    // ---- admin
    @GetMapping("/admin/presentations") public Map<String, Object> list() { return admin.list(); }
    @GetMapping("/admin/presentations/{id}") public Map<String, Object> get(@PathVariable long id) { return admin.get(id); }
    @PostMapping("/admin/presentations") public Map<String, Object> save(@RequestBody Map<String, Object> b) { return admin.save(b); }
    @PostMapping("/admin/presentations/{id}/delete") public Map<String, Object> delete(@PathVariable long id) { admin.delete(id); return Map.of("deleted", true); }
    @PostMapping("/admin/settings") public Map<String, String> settings(@RequestBody Map<String, Object> b) { return admin.saveSettings(b); }
    @PostMapping(value = "/admin/presentations/{id}/slides", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public Map<String, Object> addSlide(@PathVariable long id, @RequestParam("file") MultipartFile file, @RequestParam Map<String, String> meta) throws Exception { return admin.addSlide(id, file, meta); }
    @PostMapping("/admin/presentations/{id}/slides/{sid}") public Map<String, Object> saveSlide(@PathVariable long id, @PathVariable long sid, @RequestBody Map<String, Object> b) { admin.saveSlide(id, sid, b); return Map.of("saved", true); }
    @PostMapping(value = "/admin/presentations/{id}/slides/{sid}/file", consumes = MediaType.MULTIPART_FORM_DATA_VALUE) public Map<String, Object> replaceFile(@PathVariable long id, @PathVariable long sid, @RequestParam("file") MultipartFile file) throws Exception { return admin.replaceFile(id, sid, file); }
    @PostMapping("/admin/presentations/{id}/slides/{sid}/delete") public Map<String, Object> deleteSlide(@PathVariable long id, @PathVariable long sid) { admin.deleteSlide(id, sid); return Map.of("deleted", true); }
    @PostMapping("/admin/presentations/{id}/order") public Map<String, Object> order(@PathVariable long id, @RequestBody Map<String, Object> b) { admin.order(id, (List<?>) b.get("ids")); return Map.of("saved", true); }
    @PostMapping(value = "/admin/presentations/{id}/note-image/{which}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE) public Map<String, Object> noteImage(@PathVariable long id, @PathVariable String which, @RequestParam(value = "file", required = false) MultipartFile file) throws Exception { admin.noteImage(id, which, file); return Map.of("saved", true); }
    @GetMapping("/admin/filters") public Map<String, Object> filters() { return admin.filters(); }
    @GetMapping("/admin/presentations/{id}/assigned") public List<Map<String, Object>> assigned(@PathVariable long id) { return admin.assigned(id); }
    @PostMapping("/admin/presentations/{id}/assign") public Map<String, Object> assign(@PathVariable long id, @RequestBody Map<String, Object> b) { return admin.assign(id, b); }
    @PostMapping("/admin/presentations/{id}/assigned/{aid}/delete") public Map<String, Object> unassign(@PathVariable long id, @PathVariable long aid) { admin.unassign(id, aid); return Map.of("deleted", true); }
    @PostMapping("/admin/presentations/{id}/assigned/clear") public Map<String, Object> clear(@PathVariable long id) { admin.unassignAll(id); return Map.of("cleared", true); }

    // ---- the MR
    @GetMapping("/my/presentations") public Map<String, Object> mine() { return play.list(); }
    @GetMapping("/my/sessions/client") public List<Map<String, Object>> forClient(@RequestParam(required = false) String dcrDate, @RequestParam(required = false) String clientKind, @RequestParam(required = false) String clientId, @RequestParam(required = false) String clientName) { return play.forClient(dcrDate, clientKind, clientId, clientName); }
    @GetMapping("/my/history") public List<Map<String, Object>> history() { return play.mine(); }
    @PostMapping("/my/sessions") public Map<String, Object> start(@RequestBody Map<String, Object> b) { return play.start(b); }
    @PostMapping("/my/sessions/{sid}/progress") public Map<String, Object> progress(@PathVariable long sid, @RequestBody Map<String, Object> b) { return play.progress(sid, b, false); }
    @PostMapping("/my/sessions/{sid}/end") public Map<String, Object> end(@PathVariable long sid, @RequestBody Map<String, Object> b) { return play.progress(sid, b, true); }

    // ---- report (admin + managers)
    @GetMapping("/report/filters") public Map<String, Object> reportFilters() { return report.filters(); }
    @GetMapping("/report") public Map<String, Object> sessions(@RequestParam Map<String, String> q) { return report.sessions(q); }
    @GetMapping("/report/{id}") public Map<String, Object> detail(@PathVariable long id) { return report.detail(id); }
}
