package in.opt.sfa.tenant.dcr.unlisted;

import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/unlisted")
public class UnlistedApprovalController {
    private final UnlistedApprovalService svc;

    public UnlistedApprovalController(UnlistedApprovalService svc) { this.svc = svc; }

    @GetMapping("/filters") public Map<String, Object> filters() { return svc.filters(); }
    @GetMapping("/summary") public Map<String, Object> summary(@RequestParam Map<String, String> q) { return svc.summary(q); }
    @GetMapping("/list") public Map<String, Object> list(@RequestParam Map<String, String> q) { return svc.list(q); }
    @GetMapping("/areas") public List<Map<String, Object>> areas(@RequestParam(required = false) String empId) { return svc.areas(empId); }
    @SuppressWarnings("unchecked")
    @PostMapping("/check") public List<Map<String, Object>> check(@RequestBody Map<String, Object> b) { return svc.check((List<Map<String, Object>>) b.getOrDefault("rows", List.of())); }
    @PostMapping("/approve") public Map<String, Object> approve(@RequestBody Map<String, Object> b) { return svc.approve(b); }
    @PostMapping("/reject") public Map<String, Object> reject(@RequestBody Map<String, Object> b) { return svc.reject((List<?>) b.get("ids"), b.get("reason") == null ? null : b.get("reason").toString()); }
    @GetMapping("/history") public List<Map<String, Object>> history(@RequestParam Map<String, String> q) { return svc.history(q); }
}
