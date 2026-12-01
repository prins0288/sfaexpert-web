package in.opt.sfa.tenant.credentials;

import in.opt.sfa.common.entity.AppUser;
import in.opt.sfa.common.repository.AppUserRepository;
import in.opt.sfa.security.Authz;
import in.opt.sfa.tenant.context.TenantContext;
import in.opt.sfa.tenant.mail.MailService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

/**
 * Admin report of the logins (user name + password, kept as typed) with the share of the login details by mail. The password is shown only to the admin.
 * WhatsApp sharing needs a paid WhatsApp API and is not connected: the screen says so.
 */
@Service
public class UserCredentialService {
    static final List<String> KEYS = List.of("LOGIN_URL", "PLAY_URL", "IOS_URL", "APP_NAME", "SUPPORT_TEXT");
    private final JdbcTemplate jdbc;
    private final AppUserRepository users;
    private final MailService mail;

    public UserCredentialService(JdbcTemplate jdbc, AppUserRepository users, MailService mail) { this.jdbc = jdbc; this.users = users; this.mail = mail; }

    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }
    private static String esc(Object o) { return o == null ? "" : o.toString().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;"); }
    private void tables() { try { jdbc.queryForObject("SELECT COUNT(*) FROM credential_share_setting WHERE 1 = 0", Integer.class); } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("The share setting table is missing - run migration 144_user_credentials.sql"); } }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, String> settings() {
        Authz.requireRole("ADMIN"); tables(); Map<String, String> m = new LinkedHashMap<>(); for (String k : KEYS) m.put(k, "");
        for (Map<String, Object> r : jdbc.queryForList("SELECT setting_key, setting_value FROM credential_share_setting")) m.put((String) r.get("setting_key"), r.get("setting_value") == null ? "" : r.get("setting_value").toString());
        return m;
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, String> saveSettings(Map<String, Object> b) {
        Authz.requireRole("ADMIN"); tables();
        for (String k : KEYS) if (b.containsKey(k)) {
            String v = s(b.get(k)); if (v != null && v.length() > 400) throw new IllegalArgumentException(k + " is too long");
            if (v != null && k.endsWith("_URL") && !v.matches("(?i)^https?://[^\\s<>\"']+$")) throw new IllegalArgumentException("Write a full link starting with http:// or https:// (" + k + ")");
            if (v == null) jdbc.update("DELETE FROM credential_share_setting WHERE setting_key = ?", k);
            else jdbc.update("INSERT INTO credential_share_setting (setting_key, setting_value) VALUES (?,?) ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value)", k, v);
        }
        return settings();
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> filters() {
        Authz.requireRole("ADMIN"); Map<String, Object> m = new LinkedHashMap<>();
        m.put("divisions", jdbc.queryForList("SELECT oid AS id, division_name AS name FROM division_master WHERE status = 'Y' ORDER BY division_name")); m.put("states", jdbc.queryForList("SELECT oid AS id, state_name AS name FROM state_master ORDER BY state_name"));
        m.put("hqs", jdbc.queryForList("SELECT oid AS id, hq_name AS name FROM hq_master ORDER BY hq_name")); m.put("designations", jdbc.queryForList("SELECT id, designation AS name FROM designation_master ORDER BY hierarchy_level, designation"));
        m.put("mailReady", mailReady()); return m;
    }
    private boolean mailReady() { try { return mail.ready(); } catch (RuntimeException e) { return false; } }

    /** query: q (name / code / user name), divisionId, stateId, hqId, designationId, active (Y / N), login (Y = has a login, N = none). */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> report(Map<String, String> q) {
        Authz.requireRole("ADMIN");
        StringBuilder w = new StringBuilder(" WHERE COALESCE(e.is_vacant, 0) = 0"); List<Object> a = new ArrayList<>();
        if (s(q.get("divisionId")) != null) { w.append(" AND e.division_id = ?"); a.add(Long.valueOf(q.get("divisionId"))); }
        if (s(q.get("stateId")) != null) { w.append(" AND e.state_id = ?"); a.add(Long.valueOf(q.get("stateId"))); }
        if (s(q.get("hqId")) != null) { w.append(" AND e.hq_id = ?"); a.add(Long.valueOf(q.get("hqId"))); }
        if (s(q.get("designationId")) != null) { w.append(" AND e.designation = ?"); a.add(Long.valueOf(q.get("designationId"))); }
        if ("Y".equals(q.get("active"))) w.append(" AND e.is_active = 1"); else if ("N".equals(q.get("active"))) w.append(" AND e.is_active = 0");
        List<Map<String, Object>> emps = jdbc.queryForList("SELECT e.emp_id AS empId, e.emp_code AS empCode, e.emp_name AS empName, dv.division_name AS division, sm.state_name AS state, hq.hq_name AS hq, ds.designation, e.mobile, e.official_email AS email, e.is_active AS active "
                + "FROM emp_detail e LEFT JOIN division_master dv ON dv.oid = e.division_id LEFT JOIN state_master sm ON sm.oid = e.state_id LEFT JOIN hq_master hq ON hq.oid = e.hq_id LEFT JOIN designation_master ds ON ds.id = e.designation" + w + " ORDER BY e.emp_name LIMIT 5000", a.toArray());
        Map<String, AppUser> byEmp = new HashMap<>(); for (AppUser u : users.findByCompanyCode(TenantContext.getCompanyCode())) byEmp.put(u.getEmpId(), u);
        String needle = s(q.get("q")) == null ? null : q.get("q").toLowerCase(Locale.ROOT); String login = q.get("login");
        List<Map<String, Object>> rows = new ArrayList<>(); int withLogin = 0, withEmail = 0;
        for (Map<String, Object> r : emps) {
            AppUser u = byEmp.get((String) r.get("empId")); boolean has = u != null && s(u.getUsername()) != null;
            if ("Y".equals(login) && !has) continue; if ("N".equals(login) && has) continue;
            r.put("username", has ? u.getUsername() : null); r.put("password", has ? u.getPassword() : null); r.put("lastLogin", has ? u.getLastLoginAt() : null);
            if (needle != null && !(String.valueOf(r.get("empName")).toLowerCase(Locale.ROOT).contains(needle) || String.valueOf(r.get("empCode")).toLowerCase(Locale.ROOT).contains(needle) || (has && u.getUsername().toLowerCase(Locale.ROOT).contains(needle)))) continue;
            if (has) withLogin++; if (s(r.get("email")) != null) withEmail++; rows.add(r);
        }
        Map<String, Object> k = new LinkedHashMap<>(); k.put("total", rows.size()); k.put("withLogin", withLogin); k.put("noLogin", rows.size() - withLogin); k.put("withEmail", withEmail);
        Map<String, Object> o = new LinkedHashMap<>(); o.put("rows", rows); o.put("kpi", k); o.put("mailReady", mailReady()); return o;
    }

    /** Mail the login details (user name, password, login link, app links) to the chosen employees' official e-mail. empIds from the screen; defaultUrl = the address of this site when no login link is set. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> shareMail(List<?> empIds, String defaultUrl) {
        Authz.requireRole("ADMIN"); if (empIds == null || empIds.isEmpty()) throw new IllegalArgumentException("Choose at least one user");
        if (empIds.size() > 500) throw new IllegalArgumentException("Up to 500 users at a time");
        if (!mailReady()) throw new IllegalStateException("The mail server is not set up - fill it in Expense Setup > Email (SMTP)");
        Map<String, String> st = settings(); Map<String, AppUser> byEmp = new HashMap<>(); for (AppUser u : users.findByCompanyCode(TenantContext.getCompanyCode())) byEmp.put(u.getEmpId(), u);
        int sent = 0, noEmail = 0, noLogin = 0, failed = 0; String err = null;
        for (Object id : empIds) {
            Map<String, Object> e = jdbc.queryForList("SELECT emp_name, official_email FROM emp_detail WHERE emp_id = ?", String.valueOf(id)).stream().findFirst().orElse(null); AppUser u = byEmp.get(String.valueOf(id));
            if (e == null || u == null || s(u.getUsername()) == null) { noLogin++; continue; }
            String to = s(e.get("official_email")); if (to == null) { noEmail++; continue; }
            try { mail.send(to, "Your " + (s(st.get("APP_NAME")) == null ? "StarSFA" : st.get("APP_NAME")) + " login details", html(st, defaultUrl, esc(e.get("emp_name")), u.getUsername(), u.getPassword())); sent++; }
            catch (Exception ex) { failed++; err = ex.getMessage(); }
        }
        Map<String, Object> o = new LinkedHashMap<>(); o.put("sent", sent); o.put("noEmail", noEmail); o.put("noLogin", noLogin); o.put("failed", failed); o.put("error", err); return o;
    }

    /** The design of the mail: header band, greeting, the login box, a Login button, the app store buttons and a confidentiality note. Inline styles + tables so every mail client shows it. */
    static String html(Map<String, String> st, String defaultUrl, String name, String user, String pass) {
        String app = esc(s(st.get("APP_NAME")) == null ? "StarSFA" : st.get("APP_NAME")), url = s(st.get("LOGIN_URL")) != null ? st.get("LOGIN_URL") : defaultUrl, play = s(st.get("PLAY_URL")), ios = s(st.get("IOS_URL")), help = s(st.get("SUPPORT_TEXT"));
        StringBuilder h = new StringBuilder();
        h.append("<!DOCTYPE html><html><body style=\"margin:0;padding:0;background:#eef2f7;font-family:Segoe UI,Arial,sans-serif;color:#1f2937\">");
        h.append("<table role=\"presentation\" width=\"100%\" cellpadding=\"0\" cellspacing=\"0\" style=\"background:#eef2f7;padding:24px 0\"><tr><td align=\"center\">");
        h.append("<table role=\"presentation\" width=\"560\" cellpadding=\"0\" cellspacing=\"0\" style=\"max-width:560px;width:100%;background:#ffffff;border-radius:12px;overflow:hidden;box-shadow:0 2px 10px rgba(15,23,42,.08)\">");
        h.append("<tr><td style=\"background:linear-gradient(135deg,#1e3a8a,#2563eb);padding:26px 30px;color:#ffffff\"><div style=\"font-size:13px;letter-spacing:.08em;text-transform:uppercase;opacity:.85\">Welcome to</div><div style=\"font-size:26px;font-weight:700;margin-top:2px\">").append(app).append("</div></td></tr>");
        h.append("<tr><td style=\"padding:28px 30px 8px\"><div style=\"font-size:17px;font-weight:600\">Hello ").append(name).append(",</div><p style=\"font-size:14px;line-height:1.6;color:#4b5563;margin:10px 0 0\">Your account is ready. Please use the login details below to sign in to ").append(app).append(" on the web or on the mobile app.</p></td></tr>");
        h.append("<tr><td style=\"padding:16px 30px\"><table role=\"presentation\" width=\"100%\" cellpadding=\"0\" cellspacing=\"0\" style=\"background:#f8fafc;border:1px solid #dbe3ee;border-radius:10px\">");
        h.append("<tr><td style=\"padding:14px 18px 4px;font-size:12px;color:#6b7280;text-transform:uppercase;letter-spacing:.06em\">User name</td></tr><tr><td style=\"padding:0 18px 10px;font-size:18px;font-weight:700;font-family:Consolas,Menlo,monospace;color:#111827\">").append(esc(user)).append("</td></tr>");
        h.append("<tr><td style=\"padding:6px 18px 4px;font-size:12px;color:#6b7280;text-transform:uppercase;letter-spacing:.06em;border-top:1px dashed #dbe3ee\">Password</td></tr><tr><td style=\"padding:0 18px 14px;font-size:18px;font-weight:700;font-family:Consolas,Menlo,monospace;color:#111827\">").append(esc(pass)).append("</td></tr></table></td></tr>");
        if (s(url) != null) h.append("<tr><td align=\"center\" style=\"padding:6px 30px 6px\"><a href=\"").append(esc(url)).append("\" style=\"display:inline-block;background:#2563eb;color:#ffffff;text-decoration:none;font-weight:600;font-size:15px;padding:12px 34px;border-radius:8px\">Login now</a><div style=\"font-size:12px;color:#6b7280;margin-top:8px\">or open: <a href=\"").append(esc(url)).append("\" style=\"color:#2563eb\">").append(esc(url)).append("</a></div></td></tr>");
        if (play != null || ios != null) {
            h.append("<tr><td style=\"padding:18px 30px 4px\"><div style=\"border-top:1px solid #e5e7eb;padding-top:16px;font-size:14px;font-weight:600;text-align:center\">Get the mobile app</div><div style=\"text-align:center;margin-top:12px\">");
            if (play != null) h.append("<a href=\"").append(esc(play)).append("\" style=\"display:inline-block;background:#111827;color:#ffffff;text-decoration:none;font-size:13px;font-weight:600;padding:10px 18px;border-radius:8px;margin:4px\">&#9654; Google Play</a>");
            if (ios != null) h.append("<a href=\"").append(esc(ios)).append("\" style=\"display:inline-block;background:#111827;color:#ffffff;text-decoration:none;font-size:13px;font-weight:600;padding:10px 18px;border-radius:8px;margin:4px\">App Store</a>");
            h.append("</div></td></tr>");
        }
        h.append("<tr><td style=\"padding:18px 30px 24px\"><div style=\"background:#fffbeb;border:1px solid #fde68a;border-radius:8px;padding:10px 14px;font-size:12.5px;line-height:1.55;color:#92400e\">Keep these details confidential and do not share them with anyone.").append(help == null ? "" : "<br>" + esc(help)).append("</div></td></tr>");
        h.append("<tr><td style=\"background:#f3f4f6;padding:14px 30px;font-size:12px;color:#6b7280;text-align:center\">This is an automatic message from ").append(app).append(".</td></tr></table></td></tr></table></body></html>");
        return h.toString();
    }
}
