package in.opt.sfa.tenant.edetail;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.tenant.team.TeamScope;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

/**
 * The plan of an MR: before the call he chooses, from every brand he may show, WHICH slides go to WHICH client (and on which day). Later he shows the plan - the player plays exactly those slides in his order.
 * A showing without a plan stays possible (the brands are chosen at the time).
 */
@Service
public class EdetailPlanService {
    private final JdbcTemplate jdbc;
    private final EdetailMedia media;

    public EdetailPlanService(JdbcTemplate jdbc, EdetailMedia media) { this.jdbc = jdbc; this.media = media; }

    private static String me() { String m = TeamScope.me(); if (m == null) throw new ForbiddenException("Sign in again"); return m; }
    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }
    private void tables() { try { jdbc.queryForObject("SELECT COUNT(*) FROM edetail_plan WHERE 1 = 0", Integer.class); } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("The plan tables are missing - run migration 143_edetailing_plan.sql"); } }

    private String allowedWhere(String me) {
        boolean restricted = jdbc.queryForObject("SELECT COUNT(*) FROM edetail_assign WHERE emp_id = ?", Integer.class, me) > 0;
        return restricted ? " AND p.id IN (SELECT presentation_id FROM edetail_assign WHERE emp_id = '" + me.replace("'", "''") + "')" : "";
    }

    /** Every brand the MR may show, each with its slides - the choice list of the plan screen. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> options() {
        String me = me(); tables(); List<Map<String, Object>> out = new ArrayList<>();
        List<Map<String, Object>> brands = jdbc.queryForList("SELECT p.id, p.title FROM edetail_presentation p WHERE p.is_global = 0 AND p.is_active = 1" + allowedWhere(me) + " ORDER BY p.title");
        Set<Long> ids = new HashSet<>(); for (Map<String, Object> p : brands) ids.add(((Number) p.get("id")).longValue());
        String base = ids.isEmpty() ? null : "/api/public/edetail/media/" + media.issue(in.opt.sfa.tenant.context.TenantContext.getCompanyCode(), ids, me) + "/";   // thumbnails of the slides are shown with this
        for (Map<String, Object> p : brands) {
            List<Map<String, Object>> sl = jdbc.queryForList("SELECT id, kind, COALESCE(title, file_name) AS title, slogan FROM edetail_slide WHERE presentation_id = ? AND is_active = 1 ORDER BY sort_order, id", p.get("id"));
            if (sl.isEmpty()) continue; for (Map<String, Object> x : sl) x.put("url", base + x.get("id")); Map<String, Object> m = new LinkedHashMap<>(p); m.put("slides", sl); out.add(m);
        }
        return out;
    }

    /** status: PLANNED / DONE / (blank = all but cancelled). */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> list(String status, String clientKind, String clientId) {
        String me = me(); tables(); StringBuilder w = new StringBuilder(" WHERE pl.emp_id = ? AND pl.status <> 'CANCELLED'"); List<Object> a = new ArrayList<>(List.of(me));
        if (s(status) != null) { w.append(" AND pl.status = ?"); a.add(status); }
        if (s(clientKind) != null) { w.append(" AND pl.client_kind = ?"); a.add(Integer.valueOf(clientKind)); }
        if (s(clientId) != null) { w.append(" AND pl.client_id = ?"); a.add(Long.valueOf(clientId)); }
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT pl.id, pl.title, pl.client_kind AS clientKind, pl.client_id AS clientId, pl.client_name AS client, pl.plan_date AS planDate, pl.note, pl.status, pl.done_at AS doneAt, (SELECT COUNT(*) FROM edetail_plan_slide ps WHERE ps.plan_id = pl.id) AS slides FROM edetail_plan pl" + w + " ORDER BY pl.status, pl.plan_date IS NULL, pl.plan_date, pl.id DESC LIMIT 300", a.toArray());
        for (Map<String, Object> r : rows) r.put("slideIds", jdbc.queryForList("SELECT slide_id FROM edetail_plan_slide WHERE plan_id = ? ORDER BY sort_order, id", Long.class, r.get("id")));
        return rows;
    }

    /** body: id (edit), title, clientKind 0/1/2, clientId, clientName, planDate, note, slideIds (in the order to show). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> save(Map<String, Object> b) {
        String me = me(); tables();
        List<Long> slides = new ArrayList<>(); if (b.get("slideIds") instanceof List<?> l) for (Object x : l) { long v = Long.parseLong(String.valueOf(x)); if (!slides.contains(v)) slides.add(v); }
        if (slides.isEmpty()) throw new IllegalArgumentException("Choose at least one slide"); if (slides.size() > 200) throw new IllegalArgumentException("A plan can have up to 200 slides");
        Set<Long> ok = new HashSet<>(jdbc.queryForList("SELECT s.id FROM edetail_slide s JOIN edetail_presentation p ON p.id = s.presentation_id WHERE s.is_active = 1 AND p.is_global = 0 AND p.is_active = 1" + allowedWhere(me), Long.class));
        for (long x : slides) if (!ok.contains(x)) throw new IllegalArgumentException("A chosen slide is not available for you");
        int kind = b.get("clientKind") == null ? 0 : Integer.parseInt(String.valueOf(b.get("clientKind"))); if (kind < 0 || kind > 2) throw new IllegalArgumentException("Unknown client type");
        Long clientId = s(b.get("clientId")) == null ? null : Long.valueOf(s(b.get("clientId"))); String name = s(b.get("clientName"));
        if (kind == 1) { if (clientId == null) throw new IllegalArgumentException("Choose the client"); name = jdbc.queryForList("SELECT client_name FROM client_master WHERE id = ?", String.class, clientId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Client not found")); }
        else if (kind == 2) { if (name == null) throw new IllegalArgumentException("Write the name of the client"); clientId = null; } else { clientId = null; name = null; }
        if (name != null && name.length() > 200) name = name.substring(0, 200);
        String title = s(b.get("title")); if (title != null && title.length() > 200) throw new IllegalArgumentException("Title is too long (200 characters)");
        String note = s(b.get("note")); if (note != null && note.length() > 500) throw new IllegalArgumentException("Note is too long (500 characters)");
        java.sql.Date date = s(b.get("planDate")) == null ? null : java.sql.Date.valueOf(s(b.get("planDate")));
        Long id = s(b.get("id")) == null ? null : Long.valueOf(s(b.get("id")));
        if (id == null) { jdbc.update("INSERT INTO edetail_plan (emp_id, title, client_kind, client_id, client_name, plan_date, note) VALUES (?,?,?,?,?,?,?)", me, title, kind, clientId, name, date, note); id = jdbc.queryForObject("SELECT MAX(id) FROM edetail_plan WHERE emp_id = ?", Long.class, me); }
        else { if (jdbc.update("UPDATE edetail_plan SET title = ?, client_kind = ?, client_id = ?, client_name = ?, plan_date = ?, note = ?, updated_at = NOW() WHERE id = ? AND emp_id = ? AND status = 'PLANNED'", title, kind, clientId, name, date, note, id, me) == 0) throw new IllegalArgumentException("This plan cannot be changed (not yours, or already shown)"); jdbc.update("DELETE FROM edetail_plan_slide WHERE plan_id = ?", id); }
        int i = 0; for (long x : slides) jdbc.update("INSERT INTO edetail_plan_slide (plan_id, slide_id, sort_order) VALUES (?,?,?)", id, x, ++i * 10);
        return Map.of("id", id);
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void delete(long id) { me(); tables(); if (jdbc.update("UPDATE edetail_plan SET status = 'CANCELLED', updated_at = NOW() WHERE id = ? AND emp_id = ? AND status = 'PLANNED'", id, me()) == 0) throw new IllegalArgumentException("Only your own planned (not yet shown) plan can be removed"); }
}
