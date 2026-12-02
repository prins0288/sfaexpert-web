package in.opt.sfa.tenant.hr.calc;

import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

/**
 * The EMI schedule of a loan / salary advance. Pure calculation: no database, no clock, no policy - the interest rate and method are chosen by the admin for every loan.
 * NONE = no interest (a salary advance), FLAT = interest on the whole principal for the whole period, REDUCING = interest on the balance (the usual bank EMI).
 * Every row is rounded to paise; the LAST row takes the difference, so the principal parts always add up to the principal exactly.
 */
public final class LoanCalc {
    private LoanCalc() { }

    public enum Method { NONE, FLAT, REDUCING }

    /** One installment: seq 1.., ym = YYYYMM of the salary it is deducted from. */
    public record Row(int seq, int ym, BigDecimal opening, BigDecimal principal, BigDecimal interest, BigDecimal emi) { }

    public record Plan(List<Row> rows, BigDecimal emi, BigDecimal totalInterest, BigDecimal totalPayable) { }

    private static BigDecimal r2(BigDecimal v) { return v.setScale(2, RoundingMode.HALF_UP); }

    /** YYYYMM plus k months. */
    public static int addMonths(int ym, int k) {
        int y = ym / 100, m = ym % 100 - 1 + k;
        y += Math.floorDiv(m, 12); m = Math.floorMod(m, 12);
        return y * 100 + m + 1;
    }

    public static Plan build(BigDecimal principal, BigDecimal ratePctPerYear, Method method, int months, int firstYm) {
        if (principal == null || principal.signum() <= 0) throw new IllegalArgumentException("The amount must be more than zero");
        if (months < 1 || months > 360) throw new IllegalArgumentException("The number of EMIs must be between 1 and 360");
        if (firstYm / 100 < 2000 || firstYm % 100 < 1 || firstYm % 100 > 12) throw new IllegalArgumentException("Choose the month of the first deduction");
        BigDecimal rate = ratePctPerYear == null ? BigDecimal.ZERO : ratePctPerYear;
        if (rate.signum() < 0 || rate.compareTo(BigDecimal.valueOf(100)) > 0) throw new IllegalArgumentException("The interest rate must be between 0 and 100 percent a year");
        Method m = method == null ? Method.NONE : method;
        if (rate.signum() == 0) m = Method.NONE;
        BigDecimal p = r2(principal);
        List<Row> rows = new ArrayList<>();
        BigDecimal balance = p, totalInt = BigDecimal.ZERO;
        if (m == Method.NONE || m == Method.FLAT) {
            BigDecimal interest = m == Method.NONE ? BigDecimal.ZERO : r2(p.multiply(rate).multiply(BigDecimal.valueOf(months)).divide(BigDecimal.valueOf(1200), MathContext.DECIMAL128));
            BigDecimal pPart = r2(p.divide(BigDecimal.valueOf(months), MathContext.DECIMAL128)), iPart = r2(interest.divide(BigDecimal.valueOf(months), MathContext.DECIMAL128));
            BigDecimal paidP = BigDecimal.ZERO, paidI = BigDecimal.ZERO;
            for (int i = 1; i <= months; i++) {
                boolean last = i == months;
                BigDecimal pp = last ? p.subtract(paidP) : pPart, ii = last ? interest.subtract(paidI) : iPart;
                rows.add(new Row(i, addMonths(firstYm, i - 1), balance, pp, ii, pp.add(ii)));
                paidP = paidP.add(pp); paidI = paidI.add(ii); balance = balance.subtract(pp); totalInt = totalInt.add(ii);
            }
        } else {
            BigDecimal r = rate.divide(BigDecimal.valueOf(1200), MathContext.DECIMAL128), pow = BigDecimal.ONE.add(r).pow(months, MathContext.DECIMAL128);
            BigDecimal emi = r2(p.multiply(r).multiply(pow).divide(pow.subtract(BigDecimal.ONE), MathContext.DECIMAL128));
            for (int i = 1; i <= months; i++) {
                BigDecimal interest = r2(balance.multiply(r)), pp = i == months ? balance : emi.subtract(interest);
                if (pp.compareTo(balance) > 0) pp = balance;
                rows.add(new Row(i, addMonths(firstYm, i - 1), balance, pp, interest, pp.add(interest)));
                balance = balance.subtract(pp); totalInt = totalInt.add(interest);
            }
        }
        return new Plan(rows, rows.get(0).emi(), totalInt, p.add(totalInt));
    }
}
