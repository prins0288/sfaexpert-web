package in.opt.sfa.tenant.lms;

import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;

class LmsGraderTest {
    private static final LmsGrader.Question SINGLE = new LmsGrader.Question(1, "SINGLE", 1, Set.of(10L)), MULTI = new LmsGrader.Question(2, "MULTI", 2, Set.of(20L, 21L)), BIG = new LmsGrader.Question(3, "SINGLE", 3, Set.of(30L));

    @Test void allRightPasses() {
        LmsGrader.Result r = LmsGrader.grade(List.of(SINGLE, MULTI), Map.of(1L, Set.of(10L), 2L, Set.of(20L, 21L)), 70);
        assertEquals(3, r.score()); assertEquals(3, r.total()); assertEquals(0, new BigDecimal("100.00").compareTo(r.percent())); assertTrue(r.passed());
    }
    @Test void aMultiQuestionNeedsExactlyTheRightOptions() {
        assertFalse(LmsGrader.grade(List.of(MULTI), Map.of(2L, Set.of(20L)), 50).lines().get(0).right());            // one missing
        assertFalse(LmsGrader.grade(List.of(MULTI), Map.of(2L, Set.of(20L, 21L, 99L)), 50).lines().get(0).right()); // one extra
        assertTrue(LmsGrader.grade(List.of(MULTI), Map.of(2L, Set.of(21L, 20L)), 50).lines().get(0).right());
    }
    @Test void aSingleQuestionIsWrongWhenTwoOptionsAreSent() { assertFalse(LmsGrader.grade(List.of(SINGLE), Map.of(1L, Set.of(10L, 11L)), 50).lines().get(0).right()); }
    @Test void unansweredAndNullAnswersScoreZero() {
        assertEquals(0, LmsGrader.grade(List.of(SINGLE, MULTI), Map.of(), 70).score()); assertEquals(0, LmsGrader.grade(List.of(SINGLE), null, 70).score());
        assertFalse(LmsGrader.grade(List.of(SINGLE), Map.of(1L, Set.of()), 70).passed());
    }
    @Test void passMarkIsInclusiveAndMarksAreWeighted() {
        LmsGrader.Result r = LmsGrader.grade(List.of(SINGLE, BIG), Map.of(1L, Set.of(10L)), 25);   // 1 of 4 marks = 25 %
        assertEquals(1, r.score()); assertEquals(4, r.total()); assertEquals(0, new BigDecimal("25.00").compareTo(r.percent())); assertTrue(r.passed());
        assertFalse(LmsGrader.grade(List.of(SINGLE, BIG), Map.of(1L, Set.of(10L)), 26).passed());
    }
    @Test void aTestWithoutQuestionsNeverPasses() { assertFalse(LmsGrader.grade(List.of(), Map.of(), 1).passed()); }
    @Test void statusAfterAnAttempt() {
        assertEquals("PASSED", LmsGrader.statusAfter(true, 1, 3)); assertEquals("IN_PROGRESS", LmsGrader.statusAfter(false, 1, 3)); assertEquals("FAILED", LmsGrader.statusAfter(false, 3, 3));
        assertEquals("IN_PROGRESS", LmsGrader.statusAfter(false, 50, 0));   // 0 = unlimited attempts
    }
    @Test void criteriaMatching() {
        assertTrue(LmsAssignService.fits(List.of(), null)); assertTrue(LmsAssignService.fits(List.of(1L, 2L), 2)); assertFalse(LmsAssignService.fits(List.of(1L), 2)); assertFalse(LmsAssignService.fits(List.of(1L), null));
    }
}
