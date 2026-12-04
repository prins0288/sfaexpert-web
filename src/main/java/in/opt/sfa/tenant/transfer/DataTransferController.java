package in.opt.sfa.tenant.transfer;

import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/transfer")
public class DataTransferController {
    private final DataTransferService svc;

    public DataTransferController(DataTransferService svc) { this.svc = svc; }

    @GetMapping("/employees") public List<Map<String, Object>> employees() { return svc.employees(); }
    @GetMapping("/states") public Map<String, Object> states() { return svc.states(); }
    @GetMapping("/options") public Map<String, Object> options(@RequestParam String empId) { return svc.options(empId); }
    @PostMapping("/preview") public Map<String, Object> preview(@RequestBody Map<String, Object> b) { return svc.preview(b); }
    @PostMapping("/execute") public Map<String, Object> execute(@RequestBody Map<String, Object> b) { return svc.execute(b); }
    @GetMapping("/history") public List<Map<String, Object>> history(@RequestParam Map<String, String> q) { return svc.history(q); }
    @GetMapping("/history/{id}") public Map<String, Object> detail(@PathVariable long id) { return svc.detail(id); }
    @PostMapping("/history/{id}/rollback") public Map<String, Object> rollback(@PathVariable long id, @RequestBody Map<String, Object> b) { return svc.rollback(id, b.get("note") == null ? null : b.get("note").toString()); }
}
