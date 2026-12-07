package in.opt.sfa.tenant.empgoal;

import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/target")
public class EmployeeTargetController {
    private final EmployeeTargetService svc;

    public EmployeeTargetController(EmployeeTargetService svc) { this.svc = svc; }

    @GetMapping("/types") public List<Map<String, Object>> types(@RequestParam(defaultValue = "false") boolean all) { return svc.types(all); }
    @PostMapping("/types") public Map<String, Object> saveType(@RequestBody Map<String, Object> b) { return svc.saveType(b); }
    @GetMapping("/meta") public Map<String, Object> meta() { return svc.meta(); }
    @GetMapping("/grid") public Map<String, Object> grid(@RequestParam Long typeId, @RequestParam String empId, @RequestParam int year, @RequestParam int month, @RequestParam(required = false) String rateBasis) { return svc.grid(typeId, empId, year, month, rateBasis); }
    @PostMapping("/feed") public Map<String, Object> feed(@RequestBody Map<String, Object> b) { return svc.feed(b); }
    @PostMapping("/copy") public Map<String, Object> copy(@RequestBody Map<String, Object> b) { return svc.copy(b); }
    @PostMapping("/delete") public Map<String, Object> delete(@RequestBody Map<String, Object> b) { return svc.delete(b); }
    @GetMapping("/view") public Map<String, Object> view(@RequestParam Long typeId, @RequestParam String empId, @RequestParam int year, @RequestParam(required = false) List<Integer> months) { return svc.view(typeId, empId, year, months == null ? new ArrayList<>() : new ArrayList<>(months)); }
    @PostMapping("/view-all") public Map<String, Object> viewAll(@RequestBody Map<String, Object> b) { return svc.viewAll(b); }
    @GetMapping("/history") public List<Map<String, Object>> history(@RequestParam Map<String, String> q) { return svc.history(q); }
}
