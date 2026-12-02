package in.opt.sfa.tenant.hr.payroll;

import static org.junit.jupiter.api.Assertions.*;

import java.math.BigDecimal;
import java.util.List;
import org.junit.jupiter.api.Test;

/** Which EMIs fit into the salary: the net pay never goes below zero and the optional percent limit is respected. */
class PayrollExtrasTest {
    private static BigDecimal d(String s) { return new BigDecimal(s); }

    @Test void everythingFitsWhenThereIsEnoughSalary() { assertEquals(List.of(0, 1), PayrollExtras.fit(List.of(d("2000"), d("1000")), d("10000"), null)); }

    @Test void anEmiThatDoesNotFitWaitsForNextMonth() {
        assertEquals(List.of(0), PayrollExtras.fit(List.of(d("4000"), d("3000")), d("6000"), null));   // the second one would take the net below zero
        assertEquals(List.of(), PayrollExtras.fit(List.of(d("500")), d("0"), null));
        assertEquals(List.of(), PayrollExtras.fit(List.of(d("500")), d("-100"), null));   // a salary already negative takes no EMI
    }

    @Test void percentLimitOfTheNetSalary() {
        assertEquals(List.of(0), PayrollExtras.fit(List.of(d("4000"), d("2000")), d("20000"), d("25")));   // 25% of 20000 = 5000: 4000 fits, 4000 + 2000 does not
        assertEquals(List.of(0, 1), PayrollExtras.fit(List.of(d("4000"), d("2000")), d("20000"), d("0")));   // 0 = no limit
    }

    @Test void aSmallerLaterEmiMayStillFit() { assertEquals(List.of(1), PayrollExtras.fit(List.of(d("5000"), d("1000")), d("3000"), null)); }

    @Test void bonusKindsHaveTheirOwnLineCode() { assertEquals("OTH_DED", PayrollExtras.codeOf("DEDUCTION")); assertEquals("BONUS", PayrollExtras.codeOf("BONUS")); assertEquals("OTH_EARN", PayrollExtras.codeOf("OTHER_EARNING")); }
}
