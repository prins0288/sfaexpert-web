package in.opt.sfa.tenant.hr.payroll;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.security.UserContext;
import in.opt.sfa.tenant.hr.access.HrAccessService;
import in.opt.sfa.tenant.hr.common.AuditLogService;
import in.opt.sfa.tenant.hr.setting.HrSettingService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.*;

/** Bonus, incentive, arrear and other additions / deductions of a month: made by HR (one by one or for a group), approved by the admin, and then picked up by that month's payroll. */
@Service
public class AdjustmentService {
    static final List<String> KINDS = List.of("BONUS", "INCENTIVE", "ARREAR", "OTHER_EARNING", "DEDUCTION");
    private static final BigDecimal MAX = new BigDecimal("10000000");
    private final JdbcTemplate jdbc;
    private final HrAccessService access;
    private final AuditLogService audit;
    private final HrSettingService settings;

    public AdjustmentService(JdbcTemplate jdbc, HrAccessService access, AuditLogService audit, HrSettingService settings) { this.jdbc = jdbc; this.access = access; this.audit = audit; this.settings = settings; }

    private static String me() { return UserContext.get() == null ? null : UserContext.get().empId(); }
    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }
    private static BigDecimal amount(Object o) { BigDecimal v; try { v = new BigDecimal(String.valueOf(o)); } catch (RuntimeException e) { throw new IllegalArgumentException("Write the amount"); } if (v.signum() <= 0 || v.compareTo(MAX) > 0) throw new IllegalArgumentException("The amount must be more than zero and not more than 1,00,00,000"); return v.setScale(2, RoundingMode.HALF_UP); }
    private static int ym(Object o) { int v; try { v = Integer.parseInt(String.valueOf(o).replace("-", "")); } catch (RuntimeException e) { throw new IllegalArgumentException("Choose the month"); } int m = v % 100; if (v / 100 < 2000 || m < 1 || m > 12) throw new IllegalArgumentException("Choose the month"); return v; }
    private void tables() { try { jdbc.queryForObject("SELECT COUNT(*) FROM hr_adjustment WHERE 1 = 0", Integer.class); } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("The adjustment table is missing - run migration 145_payroll_loans_adjustments.sql"); } }
    private static void check(String kind, String head) { if (!KINDS.contains(kind)) throw new IllegalArgumentException("Choose the type"); if (head == null || head.length() > 80) throw new IllegalArgumentException("Write the name of the payment (up to 80 characters), e.g. Diwali bonus"); }

    /** body: empId, ym, kind, headName, amount, reason. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> create(Map<String, Object> b) {
        access.require("LOAN_MANAGE"); tables(); String emp = s(b.get("empId")), kind = String.valueOf(b.get("kind")).toUpperCase(), head = s(b.get("headName"));
        if (emp == null || jdbc.queryForObject("SELECT COUNT(*) FROM emp_detail WHERE emp_id = ?", Integer.class, emp) == 0) throw new IllegalArgumentException("Choose the employee");
        check(kind, head); BigDecimal amt = amount(b.get("amount")); int period = ym(b.get("ym")); String reason = s(b.get("reason")); if (reason != null && reason.length() > 300) throw new IllegalArgumentException("Reason is too long (300 characters)");
        jdbc.update("INSERT INTO hr_adjustment (emp_id, ym, kind, head_name, amount, reason, created_by) VALUES (?,?,?,?,?,?,?)", emp, period, kind, head, amt, reason, me());
        long id = jdbc.queryForObject("SELECT LAST_INSERT_ID()", Long.class); audit.log("PAY_ADJUST", id, emp, "CREATE", kind, null, head + " " + amt + " for " + period, reason); return Map.of("id", id);
    }

    /** One entry for every employee of a group: body as create, but empIds / divisions / states / hqs / designations instead of empId, and mode FIXED (amount) or PERCENT (percent of the gross salary of that month). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> createBulk(Map<String, Object> b) {
        access.require("LOAN_MANAGE"); tables(); String kind = String.valueOf(b.get("kind")).toUpperCase(), head = s(b.get("headName")); check(kind, head); int period = ym(b.get("ym"));
        boolean pct = "PERCENT".equalsIgnoreCase(String.valueOf(b.get("mode"))); BigDecimal val = amount(b.get("amount")); if (pct && val.compareTo(BigDecimal.valueOf(1000)) > 0) throw new IllegalArgumentException("A percent cannot be more than 1000");
        StringBuilder w = new StringBuilder(" WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0"); List<Object> a = new ArrayList<>(); boolean any = false;
        for (String[] f : new String[][]{{"divisions", "e.division_id"}, {"states", "e.state_id"}, {"hqs", "e.hq_id"}, {"designations", "e.designation"}, {"emps", "e.emp_id"}}) {
            if (b.get(f[0]) instanceof List<?> l && !l.isEmpty()) { any = true; w.append(" AND ").append(f[1]).append(" IN (").append(String.join(",", Collections.nCopies(l.size(), "?"))).append(")"); a.addAll(l.stream().map(Object::toString).toList()); }
        }
        if (!any && !"true".equalsIgnoreCase(String.valueOf(b.get("everyone")))) throw new IllegalArgumentException("Choose the division, state, HQ, designation or employees - or tick Everyone");
        List<String> emps = jdbc.queryForList("SELECT e.emp_id FROM emp_detail e" + w, String.class, a.toArray()); if (emps.isEmpty()) throw new IllegalArgumentException("No employee matches this choice");
        String batch = "B" + System.currentTimeMillis() % 100000000L; LocalDate end = YearMonth.of(period / 100, period % 100).atEndOfMonth(); int made = 0, noSalary = 0;
        for (String emp : emps) {
            BigDecimal amt = val;
            if (pct) { BigDecimal gross = jdbc.queryForList("SELECT gross_monthly FROM hr_emp_salary WHERE emp_id = ? AND effective_from <= ? AND (effective_to IS NULL OR effective_to >= ?) ORDER BY effective_from DESC LIMIT 1", BigDecimal.class, emp, end, end).stream().findFirst().orElse(null);
                if (gross == null) { noSalary++; continue; } amt = gross.multiply(val).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP); if (amt.signum() <= 0) continue; }
            jdbc.update("INSERT INTO hr_adjustment (emp_id, ym, kind, head_name, amount, reason, created_by, batch_ref) VALUES (?,?,?,?,?,?,?,?)", emp, period, kind, head, amt, s(b.get("reason")), me(), batch); made++;
        }
        audit.log("PAY_ADJUST", batch, null, "CREATE", kind, null, head + ": " + made + " employee(s), " + (pct ? val + "% of gross" : "Rs " + val) + " for " + period, s(b.get("reason")));
        return Map.of("created", made, "withoutSalary", noSalary, "batch", batch);
    }

    private boolean sameBlocked(Map<String, Object> row) {
        return settings.bool("MAKER_CHECKER_ON", LocalDate.now(), true) && me() != null && me().equals(row.get("created_by")) && !access.myRoles().contains("SUPER_ADMIN");
    }

    /** Approves the entries that are waiting. Entries made by the approver himself are skipped when maker-checker is on (a Super Admin may approve his own). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> approve(List<?> ids) {
        access.require("LOAN_APPROVE"); if (ids == null || ids.isEmpty()) throw new IllegalArgumentException("Choose the entries"); int ok = 0, own = 0, other = 0;
        for (Object id : ids) {
            Map<String, Object> r = jdbc.queryForList("SELECT id, status, created_by, emp_id FROM hr_adjustment WHERE id = ?", Long.valueOf(id.toString())).stream().findFirst().orElse(null);
            if (r == null || !"PENDING".equals(r.get("status"))) { other++; continue; } if (sameBlocked(r)) { own++; continue; }
            jdbc.update("UPDATE hr_adjustment SET status = 'APPROVED', approved_by = ?, approved_at = NOW() WHERE id = ?", me(), r.get("id")); audit.log("PAY_ADJUST", r.get("id"), (String) r.get("emp_id"), "UPDATE", "status", "PENDING", "APPROVED", null); ok++;
        }
        return Map.of("approved", ok, "ownEntries", own, "notPending", other);
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> reject(List<?> ids, String reason) {
        access.require("LOAN_APPROVE"); if (s(reason) == null) throw new IllegalArgumentException("Please give a reason"); int ok = 0;
        for (Object id : ids == null ? List.of() : ids) ok += jdbc.update("UPDATE hr_adjustment SET status = 'REJECTED', approved_by = ?, approved_at = NOW(), reject_reason = ? WHERE id = ? AND status = 'PENDING'", me(), reason, Long.valueOf(id.toString()));
        return Map.of("rejected", ok);
    }

    /** Cancels an entry that is not in a salary slip (the maker or HR). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void cancel(long id, String reason) {
        access.require("LOAN_MANAGE"); Map<String, Object> r = jdbc.queryForList("SELECT status, payslip_id, emp_id FROM hr_adjustment WHERE id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Entry not found"));
        if (r.get("payslip_id") != null) throw new IllegalStateException("It is already in a salary slip - delete or make that slip again first");
        if (!List.of("PENDING", "APPROVED").contains(r.get("status"))) throw new IllegalStateException("This entry cannot be cancelled");
        jdbc.update("UPDATE hr_adjustment SET status = 'CANCELLED' WHERE id = ?", id); audit.log("PAY_ADJUST", id, (String) r.get("emp_id"), "UPDATE", "status", (String) r.get("status"), "CANCELLED", reason);
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> list(Map<String, String> q) {
        access.require("LOAN_MANAGE"); tables(); StringBuilder w = new StringBuilder(" WHERE 1 = 1"); List<Object> a = new ArrayList<>();
        if (s(q.get("ym")) != null) { w.append(" AND x.ym = ?"); a.add(ym(q.get("ym"))); }
        if (s(q.get("kind")) != null) { w.append(" AND x.kind = ?"); a.add(q.get("kind")); }
        if (s(q.get("status")) != null) { w.append(" AND x.status = ?"); a.add(q.get("status")); }
        if (s(q.get("empId")) != null) { w.append(" AND x.emp_id = ?"); a.add(q.get("empId")); }
        List<Map<String, Object>> rows = jdbc.queryForList("SELECT x.id, x.emp_id AS empId, e.emp_code AS empCode, e.emp_name AS empName, x.ym, x.kind, x.head_name AS headName, x.amount, x.reason, x.status, x.created_at AS createdAt, mk.emp_name AS createdBy, ap.emp_name AS approvedBy, x.approved_at AS approvedAt, x.reject_reason AS rejectReason, x.payslip_id IS NOT NULL AS inSlip, x.batch_ref AS batch "
                + "FROM hr_adjustment x JOIN emp_detail e ON e.emp_id = x.emp_id LEFT JOIN emp_detail mk ON mk.emp_id = x.created_by LEFT JOIN emp_detail ap ON ap.emp_id = x.approved_by" + w + " ORDER BY x.ym DESC, x.id DESC LIMIT 3000", a.toArray());
        BigDecimal add = BigDecimal.ZERO, sub = BigDecimal.ZERO; int pending = 0;
        for (Map<String, Object> r : rows) { if ("PENDING".equals(r.get("status"))) pending++; if (!List.of("APPROVED", "PENDING").contains(r.get("status"))) continue; if ("DEDUCTION".equals(r.get("kind"))) sub = sub.add((BigDecimal) r.get("amount")); else add = add.add((BigDecimal) r.get("amount")); }
        Map<String, Object> k = new LinkedHashMap<>(); k.put("entries", rows.size()); k.put("pending", pending); k.put("additions", add); k.put("deductions", sub);
        Map<String, Object> o = new LinkedHashMap<>(); o.put("rows", rows); o.put("kpi", k); o.put("canApprove", access.has("LOAN_APPROVE")); o.put("expenseInSalary", settings.bool("EXPENSE_IN_SALARY", LocalDate.now(), false)); return o;
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> filters() {
        access.require("LOAN_MANAGE"); Map<String, Object> m = new LinkedHashMap<>();
        m.put("divisions", jdbc.queryForList("SELECT oid AS id, division_name AS name FROM division_master WHERE status = 'Y' ORDER BY division_name")); m.put("states", jdbc.queryForList("SELECT oid AS id, state_name AS name FROM state_master ORDER BY state_name"));
        m.put("hqs", jdbc.queryForList("SELECT oid AS id, hq_name AS name FROM hq_master ORDER BY hq_name")); m.put("designations", jdbc.queryForList("SELECT id, designation AS name FROM designation_master ORDER BY hierarchy_level, designation"));
        m.put("employees", jdbc.queryForList("SELECT e.emp_id AS id, CONCAT(e.emp_name, ' (', e.emp_code, ')') AS name FROM emp_detail e WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 ORDER BY e.emp_name")); return m;
    }
}
