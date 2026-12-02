package in.opt.sfa.tenant.hr.payroll;

import in.opt.sfa.exception.ForbiddenException;
import in.opt.sfa.security.UserContext;
import in.opt.sfa.tenant.hr.access.HrAccessService;
import in.opt.sfa.tenant.hr.calc.LoanCalc;
import in.opt.sfa.tenant.hr.common.AuditLogService;
import in.opt.sfa.tenant.hr.setting.HrSettingService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.*;

/**
 * Loans and salary advances: the request, the approval (maker-checker), the money given, the EMI schedule, skipping an EMI, part payment, foreclosure and the ledger.
 * The EMI is deducted from the salary by the payroll (PayrollExtras) from the month of the first deduction. Nothing here is a fixed policy: amount, interest, method and number of EMIs are chosen per loan.
 */
@Service
public class LoanService {
    private final JdbcTemplate jdbc;
    private final HrAccessService access;
    private final AuditLogService audit;
    private final HrSettingService settings;

    public LoanService(JdbcTemplate jdbc, HrAccessService access, AuditLogService audit, HrSettingService settings) { this.jdbc = jdbc; this.access = access; this.audit = audit; this.settings = settings; }

    private static String me() { return UserContext.get() == null ? null : UserContext.get().empId(); }
    private static BigDecimal bd(Object o) { return o == null || o.toString().isBlank() ? null : new BigDecimal(o.toString()); }
    private static String s(Object o) { return o == null || o.toString().isBlank() ? null : o.toString().trim(); }
    private static int ym(Object o) { return Integer.parseInt(String.valueOf(o).replace("-", "")); }
    private void tables() { try { jdbc.queryForObject("SELECT COUNT(*) FROM hr_loan WHERE 1 = 0", Integer.class); } catch (org.springframework.dao.DataAccessException e) { throw new IllegalStateException("The loan tables are missing - run migration 145_payroll_loans_adjustments.sql"); } }

    private static LoanCalc.Plan plan(Map<String, Object> b) {
        LoanCalc.Method m; try { m = LoanCalc.Method.valueOf(String.valueOf(b.getOrDefault("interestMethod", "NONE")).toUpperCase()); } catch (IllegalArgumentException e) { throw new IllegalArgumentException("Interest method must be NONE, FLAT or REDUCING"); }
        BigDecimal p = bd(b.get("principal")); if (p == null) throw new IllegalArgumentException("Write the amount");
        int months; try { months = Integer.parseInt(String.valueOf(b.get("tenureMonths"))); } catch (NumberFormatException e) { throw new IllegalArgumentException("Write the number of EMIs"); }
        if (s(b.get("firstDeductYm")) == null) throw new IllegalArgumentException("Choose the month of the first deduction");
        return LoanCalc.build(p, bd(b.get("interestRate")), m, months, ym(b.get("firstDeductYm")));
    }

    /** The schedule for the form, nothing saved. */
    public Map<String, Object> preview(Map<String, Object> b) {
        LoanCalc.Plan p = plan(b); Map<String, Object> o = new LinkedHashMap<>();
        o.put("emi", p.emi()); o.put("totalInterest", p.totalInterest()); o.put("totalPayable", p.totalPayable());
        o.put("rows", p.rows().stream().map(r -> { Map<String, Object> m = new LinkedHashMap<>(); m.put("seq", r.seq()); m.put("ym", r.ym()); m.put("opening", r.opening()); m.put("principal", r.principal()); m.put("interest", r.interest()); m.put("emi", r.emi()); return m; }).toList());
        return o;
    }

    private void saveSchedule(long loanId, LoanCalc.Plan p) {
        jdbc.update("DELETE FROM hr_loan_installment WHERE loan_id = ?", loanId);
        for (LoanCalc.Row r : p.rows()) jdbc.update("INSERT INTO hr_loan_installment (loan_id, seq, due_ym, opening, principal_part, interest_part, emi) VALUES (?,?,?,?,?,?,?)", loanId, r.seq(), r.ym(), r.opening(), r.principal(), r.interest(), r.emi());
    }
    private void txn(long loanId, String type, BigDecimal amount, String note) { jdbc.update("INSERT INTO hr_loan_txn (loan_id, txn_date, txn_type, amount, note, by_emp) VALUES (?,CURDATE(),?,?,?,?)", loanId, type, amount == null ? BigDecimal.ZERO : amount, note, me()); }

    private Map<String, Object> loan(long id) { return jdbc.queryForList("SELECT * FROM hr_loan WHERE id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Loan not found")); }

    // ---------------------------------------------------------------- create / request
    /** The admin / HR makes a loan or advance for an employee. It waits for approval (a second person when maker-checker is on). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> create(Map<String, Object> b) {
        access.require("LOAN_MANAGE"); tables();
        String emp = s(b.get("empId")); if (emp == null || jdbc.queryForObject("SELECT COUNT(*) FROM emp_detail WHERE emp_id = ?", Integer.class, emp) == 0) throw new IllegalArgumentException("Choose the employee");
        return insert(emp, b, true);
    }

    /** An employee asks for a loan / advance: amount, number of EMIs wanted, first month and the purpose; the terms (interest ...) are fixed by the admin when approving. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> request(Map<String, Object> b) {
        tables(); String emp = me(); if (emp == null) throw new ForbiddenException("Sign in again");
        Map<String, Object> x = new HashMap<>(b); x.put("interestRate", 0); x.put("interestMethod", "NONE");
        if (jdbc.queryForObject("SELECT COUNT(*) FROM hr_loan WHERE emp_id = ? AND status = 'REQUESTED'", Integer.class, emp) >= 3) throw new IllegalStateException("You already have 3 requests waiting - wait for them to be decided");
        return insert(emp, x, false);
    }

    private Map<String, Object> insert(String emp, Map<String, Object> b, boolean byAdmin) {
        String type = String.valueOf(b.getOrDefault("loanType", "LOAN")).toUpperCase(); if (!List.of("LOAN", "ADVANCE").contains(type)) throw new IllegalArgumentException("Type must be LOAN or ADVANCE");
        LoanCalc.Plan p = plan(b); String purpose = s(b.get("purpose")); if (purpose != null && purpose.length() > 300) throw new IllegalArgumentException("Purpose is too long (300 characters)");
        int months = Integer.parseInt(String.valueOf(b.get("tenureMonths")));
        BigDecimal rate = bd(b.get("interestRate")) == null ? BigDecimal.ZERO : bd(b.get("interestRate"));
        jdbc.update("INSERT INTO hr_loan (emp_id, loan_type, principal, interest_rate, interest_method, tenure_months, emi, total_interest, total_payable, first_deduct_ym, purpose, requested_by, remarks) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)",
                emp, type, bd(b.get("principal")), rate, rate.signum() == 0 ? "NONE" : String.valueOf(b.getOrDefault("interestMethod", "NONE")).toUpperCase(), months, p.emi(), p.totalInterest(), p.totalPayable(), ym(b.get("firstDeductYm")), purpose, me(), s(b.get("remarks")));
        long id = jdbc.queryForObject("SELECT LAST_INSERT_ID()", Long.class);
        audit.log("LOAN", id, emp, "CREATE", "loan", null, type + " " + bd(b.get("principal")) + " / " + months + " EMI" + (byAdmin ? "" : " (requested by the employee)"), purpose);
        return Map.of("id", id);
    }

    // ---------------------------------------------------------------- approve / reject / cancel / disburse
    /** Approves the loan. The approver may change the terms (amount, interest, EMIs, first month) - the schedule is made from what is approved. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public Map<String, Object> approve(long id, Map<String, Object> terms) {
        access.require("LOAN_APPROVE"); Map<String, Object> l = loan(id);
        if (!"REQUESTED".equals(l.get("status"))) throw new IllegalStateException("Only a request waiting for approval can be approved");
        sameFilter(l, "requested_by", "loan");
        Map<String, Object> b = new HashMap<>(); b.put("principal", l.get("principal")); b.put("interestRate", l.get("interest_rate")); b.put("interestMethod", l.get("interest_method")); b.put("tenureMonths", l.get("tenure_months")); b.put("firstDeductYm", l.get("first_deduct_ym"));
        if (terms != null) for (String k : List.of("principal", "interestRate", "interestMethod", "tenureMonths", "firstDeductYm")) if (terms.get(k) != null && !terms.get(k).toString().isBlank()) b.put(k, terms.get(k));
        LoanCalc.Plan p = plan(b); BigDecimal rate = bd(b.get("interestRate")) == null ? BigDecimal.ZERO : bd(b.get("interestRate"));
        jdbc.update("UPDATE hr_loan SET principal = ?, interest_rate = ?, interest_method = ?, tenure_months = ?, first_deduct_ym = ?, emi = ?, total_interest = ?, total_payable = ?, status = 'APPROVED', approved_by = ?, approved_at = NOW() WHERE id = ?",
                bd(b.get("principal")), rate, rate.signum() == 0 ? "NONE" : String.valueOf(b.get("interestMethod")).toUpperCase(), Integer.parseInt(String.valueOf(b.get("tenureMonths"))), ym(b.get("firstDeductYm")), p.emi(), p.totalInterest(), p.totalPayable(), me(), id);
        saveSchedule(id, p); audit.log("LOAN", id, (String) l.get("emp_id"), "UPDATE", "status", "REQUESTED", "APPROVED", null);
        return Map.of("ok", true);
    }

    private void sameFilter(Map<String, Object> row, String makerCol, String what) {
        if (settings.bool("MAKER_CHECKER_ON", LocalDate.now(), true) && me() != null && me().equals(row.get(makerCol)) && !access.myRoles().contains("SUPER_ADMIN"))
            throw new ForbiddenException("The person who made this " + what + " cannot approve it - another approver must");
    }

    @Transactional(transactionManager = "tenantTransactionManager")
    public void reject(long id, String reason) {
        access.require("LOAN_APPROVE"); if (s(reason) == null) throw new IllegalArgumentException("Please give a reason");
        Map<String, Object> l = loan(id); if (!"REQUESTED".equals(l.get("status"))) throw new IllegalStateException("Only a request waiting for approval can be rejected");
        jdbc.update("UPDATE hr_loan SET status = 'REJECTED', approved_by = ?, approved_at = NOW(), reject_reason = ? WHERE id = ?", me(), reason, id); audit.log("LOAN", id, (String) l.get("emp_id"), "UPDATE", "status", "REQUESTED", "REJECTED", reason);
    }

    /** The employee withdraws his own waiting request, or the admin cancels a loan that has not been given / has no EMI taken yet. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void cancel(long id, String reason) {
        Map<String, Object> l = loan(id); boolean mine = me() != null && me().equals(l.get("emp_id")) && "REQUESTED".equals(l.get("status"));
        if (!mine) { access.require("LOAN_MANAGE"); if (s(reason) == null) throw new IllegalArgumentException("Please give a reason"); }
        if (!List.of("REQUESTED", "APPROVED").contains(l.get("status"))) throw new IllegalStateException("This loan cannot be cancelled any more");
        if (jdbc.queryForObject("SELECT COUNT(*) FROM hr_loan_installment WHERE loan_id = ? AND (payslip_id IS NOT NULL OR status = 'PAID')", Integer.class, id) > 0) throw new IllegalStateException("An EMI is already taken - foreclose the loan instead");
        if (l.get("disbursed_at") != null) throw new IllegalStateException("The money is already given - foreclose the loan instead");
        jdbc.update("UPDATE hr_loan SET status = 'CANCELLED', remarks = COALESCE(?, remarks) WHERE id = ?", reason, id); txn(id, "CANCEL", null, reason); audit.log("LOAN", id, (String) l.get("emp_id"), "UPDATE", "status", (String) l.get("status"), "CANCELLED", reason);
    }

    /** The money has been given to the employee (the EMIs start only after this). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void disburse(long id, String date, String mode, String ref) {
        access.require("LOAN_MANAGE"); Map<String, Object> l = loan(id);
        if (!"APPROVED".equals(l.get("status")) || l.get("disbursed_at") != null) throw new IllegalStateException("Only an approved loan that is not given yet can be marked as given");
        LocalDate d = s(date) == null ? LocalDate.now() : LocalDate.parse(date); if (d.isAfter(LocalDate.now())) throw new IllegalArgumentException("The date cannot be in the future");
        jdbc.update("UPDATE hr_loan SET disbursed_at = ?, disburse_mode = ?, disburse_ref = ? WHERE id = ?", d, s(mode), s(ref), id); txn(id, "DISBURSE", (BigDecimal) l.get("principal"), (s(mode) == null ? "" : s(mode)) + (s(ref) == null ? "" : " " + s(ref)));
        audit.log("LOAN", id, (String) l.get("emp_id"), "UPDATE", "disbursed", null, d + " " + l.get("principal"), null);
    }

    // ---------------------------------------------------------------- change the schedule
    private BigDecimal outstanding(long loanId) { return jdbc.queryForObject("SELECT COALESCE(SUM(principal_part), 0) FROM hr_loan_installment WHERE loan_id = ? AND status = 'SCHEDULED' AND payslip_id IS NULL", BigDecimal.class, loanId); }

    /** One EMI is not deducted this time: it is added at the end of the schedule (the loan gets one month longer). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void skip(long loanId, long instId, String reason) {
        access.require("LOAN_MANAGE"); if (s(reason) == null) throw new IllegalArgumentException("Please give a reason"); Map<String, Object> l = loan(loanId);
        if (!"APPROVED".equals(l.get("status"))) throw new IllegalStateException("This loan is not running");
        Map<String, Object> i = jdbc.queryForList("SELECT * FROM hr_loan_installment WHERE id = ? AND loan_id = ?", instId, loanId).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("EMI not found"));
        if (!"SCHEDULED".equals(i.get("status")) || i.get("payslip_id") != null) throw new IllegalStateException("This EMI is already deducted or finished");
        Map<String, Object> end = jdbc.queryForList("SELECT MAX(seq) AS seq, MAX(due_ym) AS ym FROM hr_loan_installment WHERE loan_id = ?", loanId).get(0);
        jdbc.update("UPDATE hr_loan_installment SET status = 'SKIPPED', note = ? WHERE id = ?", reason, instId);
        jdbc.update("INSERT INTO hr_loan_installment (loan_id, seq, due_ym, opening, principal_part, interest_part, emi, note) VALUES (?,?,?,?,?,?,?,?)", loanId, ((Number) end.get("seq")).intValue() + 1, LoanCalc.addMonths(((Number) end.get("ym")).intValue(), 1), i.get("opening"), i.get("principal_part"), i.get("interest_part"), i.get("emi"), "moved from EMI " + i.get("seq"));
        txn(loanId, "SKIP", (BigDecimal) i.get("emi"), "EMI " + i.get("seq") + ": " + reason); audit.log("LOAN", loanId, (String) l.get("emp_id"), "UPDATE", "emi", "EMI " + i.get("seq"), "SKIPPED", reason);
    }

    /** Money received from the employee outside the salary reduces the principal: the EMIs that are left are made again for the smaller balance (same number of EMIs). */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void partPayment(long loanId, BigDecimal amount, String note) {
        access.require("LOAN_MANAGE"); Map<String, Object> l = loan(loanId);
        if (!"APPROVED".equals(l.get("status")) || l.get("disbursed_at") == null) throw new IllegalStateException("This loan is not running");
        BigDecimal out = outstanding(loanId); if (amount == null || amount.signum() <= 0) throw new IllegalArgumentException("Write the amount received");
        if (amount.compareTo(out) >= 0) throw new IllegalArgumentException("The amount is the whole balance (" + out + ") or more - use Foreclose");
        List<Map<String, Object>> left = jdbc.queryForList("SELECT id, seq, due_ym FROM hr_loan_installment WHERE loan_id = ? AND status = 'SCHEDULED' AND payslip_id IS NULL ORDER BY seq", loanId);
        int firstYm = ((Number) left.get(0).get("due_ym")).intValue(), n = left.size(), firstSeq = ((Number) left.get(0).get("seq")).intValue();
        LoanCalc.Plan p = LoanCalc.build(out.subtract(amount), (BigDecimal) l.get("interest_rate"), LoanCalc.Method.valueOf((String) l.get("interest_method")), n, firstYm);
        jdbc.update("DELETE FROM hr_loan_installment WHERE loan_id = ? AND status = 'SCHEDULED' AND payslip_id IS NULL", loanId);
        for (LoanCalc.Row r : p.rows()) jdbc.update("INSERT INTO hr_loan_installment (loan_id, seq, due_ym, opening, principal_part, interest_part, emi, note) VALUES (?,?,?,?,?,?,?,?)", loanId, firstSeq + r.seq() - 1, r.ym(), r.opening(), r.principal(), r.interest(), r.emi(), "after part payment");
        jdbc.update("UPDATE hr_loan SET emi = ? WHERE id = ?", p.emi(), loanId); txn(loanId, "PART_PAYMENT", amount, note); audit.log("LOAN", loanId, (String) l.get("emp_id"), "UPDATE", "part payment", out.toPlainString(), out.subtract(amount).toPlainString(), note);
    }

    /** The employee pays the whole balance (or the company waives it): the EMIs that are left are closed and the loan is finished. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void foreclose(long loanId, BigDecimal received, String note) {
        access.require("LOAN_MANAGE"); Map<String, Object> l = loan(loanId);
        if (!"APPROVED".equals(l.get("status")) || l.get("disbursed_at") == null) throw new IllegalStateException("This loan is not running");
        BigDecimal out = outstanding(loanId);
        jdbc.update("UPDATE hr_loan_installment SET status = 'PAID', note = 'foreclosed' WHERE loan_id = ? AND status = 'SCHEDULED' AND payslip_id IS NULL", loanId);
        jdbc.update("UPDATE hr_loan SET status = 'CLOSED', closed_at = NOW() WHERE id = ?", loanId); txn(loanId, "FORECLOSE", received == null ? out : received, note);
        audit.log("LOAN", loanId, (String) l.get("emp_id"), "UPDATE", "status", "APPROVED", "CLOSED (foreclosed, balance " + out + ")", note);
    }

    /** Called when a payroll month is approved: its EMIs are written into the ledger and loans with nothing left are closed. */
    @Transactional(transactionManager = "tenantTransactionManager")
    public void onRunApproved(long runId) {
        try {
            for (Map<String, Object> i : jdbc.queryForList("SELECT i.id, i.loan_id, i.seq, i.emi FROM hr_loan_installment i JOIN hr_payslip s ON s.id = i.payslip_id WHERE s.run_id = ?", runId)) {
                String key = "EMI #" + i.get("id");
                if (jdbc.queryForObject("SELECT COUNT(*) FROM hr_loan_txn WHERE loan_id = ? AND txn_type = 'EMI' AND note = ?", Integer.class, i.get("loan_id"), key) == 0)
                    jdbc.update("INSERT INTO hr_loan_txn (loan_id, txn_date, txn_type, amount, note, by_emp) VALUES (?,CURDATE(),'EMI',?,?,?)", i.get("loan_id"), i.get("emi"), key, me());
            }
            for (Long id : jdbc.queryForList("SELECT l.id FROM hr_loan l WHERE l.status = 'APPROVED' AND l.disbursed_at IS NOT NULL AND NOT EXISTS (SELECT 1 FROM hr_loan_installment i WHERE i.loan_id = l.id AND i.status = 'SCHEDULED' AND i.payslip_id IS NULL)", Long.class)) {
                jdbc.update("UPDATE hr_loan SET status = 'CLOSED', closed_at = NOW() WHERE id = ?", id); txn(id, "CLOSE", null, "all EMIs deducted");
            }
        } catch (org.springframework.dao.DataAccessException e) { /* migration 145 not run yet: nothing to do */ }
    }

    // ---------------------------------------------------------------- read
    private static final String LIST_SQL = "SELECT l.id, l.emp_id AS empId, e.emp_code AS empCode, e.emp_name AS empName, d.designation, l.loan_type AS loanType, l.principal, l.interest_rate AS interestRate, l.interest_method AS interestMethod, l.tenure_months AS tenureMonths, l.emi, l.total_interest AS totalInterest, l.total_payable AS totalPayable, l.first_deduct_ym AS firstDeductYm, l.purpose, l.status, l.requested_at AS requestedAt, l.disbursed_at AS disbursedAt, l.reject_reason AS rejectReason, "
            + "(SELECT COALESCE(SUM(i.emi), 0) FROM hr_loan_installment i WHERE i.loan_id = l.id AND i.status = 'SCHEDULED' AND i.payslip_id IS NULL) AS balance, (SELECT COALESCE(SUM(i.emi), 0) FROM hr_loan_installment i WHERE i.loan_id = l.id AND i.payslip_id IS NOT NULL) AS recovered, "
            + "(SELECT COUNT(*) FROM hr_loan_installment i WHERE i.loan_id = l.id AND i.payslip_id IS NOT NULL) AS emisDone FROM hr_loan l JOIN emp_detail e ON e.emp_id = l.emp_id LEFT JOIN designation_master d ON d.id = e.designation";

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> list(Map<String, String> q) {
        access.require("LOAN_MANAGE"); tables(); StringBuilder w = new StringBuilder(" WHERE 1 = 1"); List<Object> a = new ArrayList<>();
        if (s(q.get("status")) != null) { w.append(" AND l.status = ?"); a.add(q.get("status")); }
        if (s(q.get("loanType")) != null) { w.append(" AND l.loan_type = ?"); a.add(q.get("loanType")); }
        if (s(q.get("empId")) != null) { w.append(" AND l.emp_id = ?"); a.add(q.get("empId")); }
        if (s(q.get("q")) != null) { w.append(" AND (e.emp_name LIKE ? OR e.emp_code LIKE ?)"); String like = "%" + q.get("q").replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%"; a.add(like); a.add(like); }
        List<Map<String, Object>> rows = jdbc.queryForList(LIST_SQL + w + " ORDER BY l.id DESC LIMIT 2000", a.toArray());
        BigDecimal given = BigDecimal.ZERO, balance = BigDecimal.ZERO; int running = 0, waiting = 0;
        for (Map<String, Object> r : rows) { String st = (String) r.get("status"); if ("REQUESTED".equals(st)) waiting++; if ("APPROVED".equals(st) && r.get("disbursedAt") != null) { running++; given = given.add((BigDecimal) r.get("principal")); balance = balance.add((BigDecimal) r.get("balance")); } }
        int thisYm = LocalDate.now().getYear() * 100 + LocalDate.now().getMonthValue();
        BigDecimal due = jdbc.queryForObject("SELECT COALESCE(SUM(i.emi), 0) FROM hr_loan_installment i JOIN hr_loan l ON l.id = i.loan_id WHERE l.status = 'APPROVED' AND l.disbursed_at IS NOT NULL AND i.status = 'SCHEDULED' AND i.payslip_id IS NULL AND i.due_ym <= ?", BigDecimal.class, thisYm);
        Map<String, Object> k = new LinkedHashMap<>(); k.put("running", running); k.put("waiting", waiting); k.put("given", given); k.put("balance", balance); k.put("dueThisMonth", due);
        Map<String, Object> o = new LinkedHashMap<>(); o.put("rows", rows); o.put("kpi", k); return o;
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> employees() {
        access.require("LOAN_MANAGE");
        return jdbc.queryForList("SELECT e.emp_id AS id, CONCAT(e.emp_name, ' (', e.emp_code, ')') AS name FROM emp_detail e WHERE e.is_active = 1 AND COALESCE(e.is_vacant, 0) = 0 ORDER BY e.emp_name");
    }

    /** One loan in full: terms, the EMI schedule (which EMI went into which salary) and the ledger. */
    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public Map<String, Object> get(long id) {
        Map<String, Object> head = jdbc.queryForList(LIST_SQL + " WHERE l.id = ?", id).stream().findFirst().orElseThrow(() -> new IllegalArgumentException("Loan not found"));
        if (!(me() != null && me().equals(head.get("empId")))) access.require("LOAN_MANAGE");
        Map<String, Object> o = new LinkedHashMap<>(head);
        o.put("schedule", jdbc.queryForList("SELECT i.id, i.seq, i.due_ym AS ym, i.opening, i.principal_part AS principal, i.interest_part AS interest, i.emi, i.status, i.payslip_id IS NOT NULL AS inSlip, (s.approved_at IS NOT NULL) AS slipApproved, i.note FROM hr_loan_installment i LEFT JOIN hr_payslip s ON s.id = i.payslip_id WHERE i.loan_id = ? ORDER BY i.seq", id));
        o.put("ledger", jdbc.queryForList("SELECT t.txn_date AS date, t.txn_type AS type, t.amount, t.note, e.emp_name AS byName FROM hr_loan_txn t LEFT JOIN emp_detail e ON e.emp_id = t.by_emp WHERE t.loan_id = ? ORDER BY t.id", id));
        o.put("canManage", access.has("LOAN_MANAGE")); o.put("canApprove", access.has("LOAN_APPROVE"));
        return o;
    }

    @Transactional(transactionManager = "tenantTransactionManager", readOnly = true)
    public List<Map<String, Object>> mine() { tables(); return jdbc.queryForList(LIST_SQL + " WHERE l.emp_id = ? ORDER BY l.id DESC LIMIT 100", me()); }
}
