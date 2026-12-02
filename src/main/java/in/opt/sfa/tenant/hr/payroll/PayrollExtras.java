package in.opt.sfa.tenant.hr.payroll;

import in.opt.sfa.tenant.hr.setting.HrSettingService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.TextStyle;
import java.util.*;

/**
 * What goes into a salary slip besides the salary structure: the admin-approved bonus / incentive / arrear / other additions and deductions of the month, the admin-approved expense statements (when the company pays expense with the salary),
 * and the loan / advance EMIs that fall due. Everything is linked to the slip it went into, so deleting or making the slip again releases it and it is picked up again - nothing is paid or recovered twice.
 */
@Component
public class PayrollExtras {
    private final JdbcTemplate jdbc;
    private final HrSettingService settings;

    public PayrollExtras(JdbcTemplate jdbc, HrSettingService settings) { this.jdbc = jdbc; this.settings = settings; }

    private static BigDecimal bd(Object o) { return o == null ? BigDecimal.ZERO : new BigDecimal(o.toString()); }
    static String codeOf(String kind) { return switch (kind) { case "BONUS" -> "BONUS"; case "INCENTIVE" -> "INCENTIVE"; case "ARREAR" -> "ARREAR"; case "DEDUCTION" -> "OTH_DED"; default -> "OTH_EARN"; }; }

    /** The pure decision of the EMIs: which installments fit into what is left of the salary (in the order given), under the optional percent limit. */
    static List<Integer> fit(List<BigDecimal> emis, BigDecimal availableNet, BigDecimal maxPct) {
        BigDecimal avail = availableNet.max(BigDecimal.ZERO);
        if (maxPct != null && maxPct.signum() > 0) avail = avail.min(availableNet.multiply(maxPct).divide(BigDecimal.valueOf(100), 2, RoundingMode.DOWN).max(BigDecimal.ZERO));
        List<Integer> take = new ArrayList<>(); BigDecimal used = BigDecimal.ZERO;
        for (int i = 0; i < emis.size(); i++) if (used.add(emis.get(i)).compareTo(avail) <= 0) { take.add(i); used = used.add(emis.get(i)); }
        return take;
    }

    /** Adds the extra lines to a slip that was just inserted and fixes its totals. net = the net pay the structure gave. Returns the net after the extras. */
    public BigDecimal apply(long slipId, String empId, YearMonth ym, BigDecimal net) {
        int ymNum = ym.getYear() * 100 + ym.getMonthValue(); LocalDate last = ym.atEndOfMonth();
        int sort = jdbc.queryForObject("SELECT COALESCE(MAX(sort_order), 0) FROM hr_payslip_line WHERE payslip_id = ?", Integer.class, slipId) + 1;
        BigDecimal earn = BigDecimal.ZERO, ded = BigDecimal.ZERO;
        record L(String code, String name, String type, BigDecimal amount) { }
        List<L> lines = new ArrayList<>();
        // 1) bonus / incentive / arrear / other additions and deductions that the admin approved for this month
        for (Map<String, Object> a : jdbc.queryForList("SELECT id, kind, head_name, amount FROM hr_adjustment WHERE emp_id = ? AND ym = ? AND status = 'APPROVED' AND payslip_id IS NULL ORDER BY id", empId, ymNum)) {
            boolean d = "DEDUCTION".equals(a.get("kind")); BigDecimal amt = bd(a.get("amount"));
            lines.add(new L(codeOf((String) a.get("kind")), (String) a.get("head_name"), d ? "DEDUCTION" : "EARNING", amt));
            if (d) ded = ded.add(amt); else earn = earn.add(amt);
            jdbc.update("UPDATE hr_adjustment SET payslip_id = ? WHERE id = ?", slipId, a.get("id"));
        }
        // 2) expense approved by the admin, when the company pays it with the salary: each statement once
        if (settings.bool("EXPENSE_IN_SALARY", last, false)) {
            int from = settings.integer("EXPENSE_SALARY_FROM_YM", last).orElse(in.opt.sfa.tenant.hr.calc.LoanCalc.addMonths(ymNum, -1));   // no start month set: only the expense of last month and later (the usual month of approval), never an old backlog
            for (Map<String, Object> s : jdbc.queryForList("SELECT s.id, s.exp_year, s.exp_month, s.total_amount FROM expense_statement s WHERE s.emp_id = ? AND s.status = 'APPROVED' AND s.admin_at IS NOT NULL AND s.total_amount > 0 AND s.exp_year * 100 + s.exp_month BETWEEN ? AND ? "
                    + "AND NOT EXISTS (SELECT 1 FROM hr_payslip_expense x WHERE x.statement_id = s.id) ORDER BY s.exp_year, s.exp_month", empId, from, ymNum)) {
                BigDecimal amt = bd(s.get("total_amount")); int m = ((Number) s.get("exp_month")).intValue();
                lines.add(new L("EXP_REIMB", "Expense reimbursement - " + java.time.Month.of(m).getDisplayName(TextStyle.SHORT, Locale.ENGLISH) + " " + s.get("exp_year"), "EARNING", amt)); earn = earn.add(amt);
                jdbc.update("INSERT INTO hr_payslip_expense (payslip_id, statement_id, amount) VALUES (?,?,?)", slipId, s.get("id"), amt);
            }
        }
        // 3) loan / advance EMIs that are due (also the ones of an earlier month that could not be deducted then), as far as the salary allows
        BigDecimal base = net.add(earn).subtract(ded);
        List<Map<String, Object>> due = jdbc.queryForList("SELECT i.id, i.seq, i.emi, l.loan_type, l.purpose, l.tenure_months FROM hr_loan_installment i JOIN hr_loan l ON l.id = i.loan_id WHERE l.emp_id = ? AND l.status = 'APPROVED' AND l.disbursed_at IS NOT NULL "
                + "AND i.status = 'SCHEDULED' AND i.payslip_id IS NULL AND i.due_ym <= ? ORDER BY i.due_ym, i.loan_id, i.seq", empId, ymNum);
        if (!due.isEmpty()) {
            List<Integer> take = fit(due.stream().map(r -> bd(r.get("emi"))).toList(), base, settings.decimal("LOAN_MAX_DEDUCT_PCT", last).orElse(BigDecimal.ZERO));
            for (int idx : take) {
                Map<String, Object> r = due.get(idx); BigDecimal amt = bd(r.get("emi")); boolean adv = "ADVANCE".equals(r.get("loan_type"));
                String what = adv ? "Salary advance recovery" : "Loan EMI"; String p = r.get("purpose") == null ? "" : " - " + r.get("purpose").toString().trim();
                String name = what + " " + r.get("seq") + "/" + r.get("tenure_months") + (p.length() > 30 ? p.substring(0, 30) : p);
                lines.add(new L(adv ? "ADV_REC" : "LOAN_EMI", name.length() > 80 ? name.substring(0, 80) : name, "DEDUCTION", amt)); ded = ded.add(amt);
                jdbc.update("UPDATE hr_loan_installment SET payslip_id = ? WHERE id = ?", slipId, r.get("id"));
            }
        }
        for (L l : lines) jdbc.update("INSERT INTO hr_payslip_line (payslip_id, head_code, head_name, line_type, amount, sort_order) VALUES (?,?,?,?,?,?)", slipId, l.code(), l.name(), l.type(), l.amount(), sort++);
        if (!lines.isEmpty()) jdbc.update("UPDATE hr_payslip SET gross_earnings = gross_earnings + ?, total_deductions = total_deductions + ?, net_pay = net_pay + ? - ? WHERE id = ?", earn, ded, earn, ded, slipId);
        return net.add(earn).subtract(ded);
    }
}
