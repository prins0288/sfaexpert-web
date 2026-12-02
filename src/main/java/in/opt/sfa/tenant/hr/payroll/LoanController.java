package in.opt.sfa.tenant.hr.payroll;

import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/** Loans, salary advances, bonus and other pay adjustments of the payroll. */
@RestController
@RequestMapping("/api/hr")
public class LoanController {
    private final LoanService loans;
    private final AdjustmentService adj;

    public LoanController(LoanService loans, AdjustmentService adj) { this.loans = loans; this.adj = adj; }

    private static String s(Map<String, Object> b, String k) { return b == null || b.get(k) == null ? null : b.get(k).toString(); }

    // loans and advances: HR / admin
    @GetMapping("/loans") public Map<String, Object> list(@RequestParam Map<String, String> q) { return loans.list(q); }
    @GetMapping("/loans/employees") public List<Map<String, Object>> employees() { return loans.employees(); }
    @PostMapping("/loans/preview") public Map<String, Object> preview(@RequestBody Map<String, Object> b) { return loans.preview(b); }
    @PostMapping("/loans") public Map<String, Object> create(@RequestBody Map<String, Object> b) { return loans.create(b); }
    @GetMapping("/loans/{id}") public Map<String, Object> get(@PathVariable long id) { return loans.get(id); }
    @PostMapping("/loans/{id}/approve") public Map<String, Object> approve(@PathVariable long id, @RequestBody(required = false) Map<String, Object> b) { return loans.approve(id, b); }
    @PostMapping("/loans/{id}/reject") public Map<String, Object> reject(@PathVariable long id, @RequestBody Map<String, Object> b) { loans.reject(id, s(b, "reason")); return Map.of("ok", true); }
    @PostMapping("/loans/{id}/cancel") public Map<String, Object> cancel(@PathVariable long id, @RequestBody(required = false) Map<String, Object> b) { loans.cancel(id, s(b, "reason")); return Map.of("ok", true); }
    @PostMapping("/loans/{id}/disburse") public Map<String, Object> disburse(@PathVariable long id, @RequestBody Map<String, Object> b) { loans.disburse(id, s(b, "date"), s(b, "mode"), s(b, "ref")); return Map.of("ok", true); }
    @PostMapping("/loans/{id}/skip/{instId}") public Map<String, Object> skip(@PathVariable long id, @PathVariable long instId, @RequestBody Map<String, Object> b) { loans.skip(id, instId, s(b, "reason")); return Map.of("ok", true); }
    @PostMapping("/loans/{id}/part-payment") public Map<String, Object> part(@PathVariable long id, @RequestBody Map<String, Object> b) { loans.partPayment(id, new BigDecimal(s(b, "amount")), s(b, "note")); return Map.of("ok", true); }
    @PostMapping("/loans/{id}/foreclose") public Map<String, Object> foreclose(@PathVariable long id, @RequestBody(required = false) Map<String, Object> b) { loans.foreclose(id, s(b, "amount") == null ? null : new BigDecimal(s(b, "amount")), s(b, "note")); return Map.of("ok", true); }
    // the employee's own
    @GetMapping("/my-loans") public List<Map<String, Object>> mine() { return loans.mine(); }
    @PostMapping("/my-loans") public Map<String, Object> request(@RequestBody Map<String, Object> b) { return loans.request(b); }
    // bonus and other adjustments
    @GetMapping("/adjustments") public Map<String, Object> adjustments(@RequestParam Map<String, String> q) { return adj.list(q); }
    @GetMapping("/adjustments/filters") public Map<String, Object> adjFilters() { return adj.filters(); }
    @PostMapping("/adjustments") public Map<String, Object> adjCreate(@RequestBody Map<String, Object> b) { return adj.create(b); }
    @PostMapping("/adjustments/bulk") public Map<String, Object> adjBulk(@RequestBody Map<String, Object> b) { return adj.createBulk(b); }
    @PostMapping("/adjustments/approve") public Map<String, Object> adjApprove(@RequestBody Map<String, Object> b) { return adj.approve((List<?>) b.get("ids")); }
    @PostMapping("/adjustments/reject") public Map<String, Object> adjReject(@RequestBody Map<String, Object> b) { return adj.reject((List<?>) b.get("ids"), s(b, "reason")); }
    @PostMapping("/adjustments/{id}/cancel") public Map<String, Object> adjCancel(@PathVariable long id, @RequestBody(required = false) Map<String, Object> b) { adj.cancel(id, s(b, "reason")); return Map.of("ok", true); }
}
