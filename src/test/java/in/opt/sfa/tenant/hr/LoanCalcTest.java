package in.opt.sfa.tenant.hr;

import static org.junit.jupiter.api.Assertions.*;

import in.opt.sfa.tenant.hr.calc.LoanCalc;
import in.opt.sfa.tenant.hr.calc.LoanCalc.Method;
import java.math.BigDecimal;
import org.junit.jupiter.api.Test;

class LoanCalcTest {
    private static BigDecimal d(String s) { return new BigDecimal(s); }

    @Test void advanceWithoutInterestSplitsEvenlyAndLastRowTakesTheRest() {
        LoanCalc.Plan p = LoanCalc.build(d("10000"), d("0"), Method.NONE, 3, 202604);
        assertEquals(3, p.rows().size());
        assertEquals(d("3333.33"), p.rows().get(0).emi()); assertEquals(d("3333.34"), p.rows().get(2).emi());
        assertEquals(d("10000.00"), p.rows().stream().map(LoanCalc.Row::principal).reduce(BigDecimal.ZERO, BigDecimal::add));
        assertEquals(d("0"), p.totalInterest().stripTrailingZeros().equals(BigDecimal.ZERO) ? d("0") : p.totalInterest());
        assertEquals(202604, p.rows().get(0).ym()); assertEquals(202606, p.rows().get(2).ym());
    }

    @Test void flatInterestIsOnTheWholePrincipal() {
        LoanCalc.Plan p = LoanCalc.build(d("12000"), d("10"), Method.FLAT, 12, 202601);   // 12000 x 10% x 1 year = 1200
        assertEquals(d("1200.00"), p.totalInterest()); assertEquals(d("13200.00"), p.totalPayable()); assertEquals(d("1100.00"), p.emi());
    }

    @Test void reducingBalanceMatchesTheBankEmi() {
        LoanCalc.Plan p = LoanCalc.build(d("100000"), d("12"), Method.REDUCING, 12, 202601);   // the usual EMI of 1,00,000 at 12% for 12 months is 8884.88
        assertEquals(d("8884.88"), p.emi());
        assertEquals(d("100000.00"), p.rows().stream().map(LoanCalc.Row::principal).reduce(BigDecimal.ZERO, BigDecimal::add));
        assertEquals(0, p.rows().get(11).opening().subtract(p.rows().get(11).principal()).signum());   // the balance ends at exactly zero
        assertTrue(p.rows().get(0).interest().compareTo(p.rows().get(11).interest()) > 0);   // interest falls as the balance falls
    }

    @Test void zeroRateWithAMethodIsTreatedAsNoInterest() {
        assertEquals(d("0"), LoanCalc.build(d("5000"), d("0"), Method.REDUCING, 5, 202601).totalInterest().stripTrailingZeros().equals(BigDecimal.ZERO) ? d("0") : d("1"));
    }

    @Test void monthsRollOverTheYear() { assertEquals(202701, LoanCalc.addMonths(202612, 1)); assertEquals(202511, LoanCalc.addMonths(202601, -2)); }

    @Test void badInputIsRefused() {
        assertThrows(IllegalArgumentException.class, () -> LoanCalc.build(d("0"), d("0"), Method.NONE, 3, 202601));
        assertThrows(IllegalArgumentException.class, () -> LoanCalc.build(d("100"), d("0"), Method.NONE, 0, 202601));
        assertThrows(IllegalArgumentException.class, () -> LoanCalc.build(d("100"), d("150"), Method.FLAT, 3, 202601));
        assertThrows(IllegalArgumentException.class, () -> LoanCalc.build(d("100"), d("0"), Method.NONE, 3, 202613));
    }
}
