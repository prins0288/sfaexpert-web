package in.opt.sfa.tenant.credentials;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/credentials")
public class UserCredentialController {
    private final UserCredentialService svc;

    public UserCredentialController(UserCredentialService svc) { this.svc = svc; }

    @GetMapping("/filters") public Map<String, Object> filters() { return svc.filters(); }
    @GetMapping("/report") public Map<String, Object> report(@RequestParam Map<String, String> q) { return svc.report(q); }
    @GetMapping("/settings") public Map<String, String> settings() { return svc.settings(); }
    @PostMapping("/settings") public Map<String, String> save(@RequestBody Map<String, Object> b) { return svc.saveSettings(b); }
    @PostMapping("/share/mail") public Map<String, Object> mail(@RequestBody Map<String, Object> b, HttpServletRequest rq) {
        String base = rq.getScheme() + "://" + rq.getServerName() + ((rq.getServerPort() == 80 || rq.getServerPort() == 443) ? "" : ":" + rq.getServerPort()) + rq.getContextPath() + "/";
        return svc.shareMail(b.get("empIds") instanceof List<?> l ? l : List.of(), base);
    }
}
