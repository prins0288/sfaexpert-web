package in.opt.sfa.tenant.lms;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;

/** Marks a test. Pure code (no database): a SINGLE question is right when the one right option is chosen; a MULTI question is right only when exactly the right options are chosen (none missing, none extra). */
public final class LmsGrader {
    private LmsGrader() { }

    public record Question(long id, String type, int marks, Set<Long> correct) { }
    public record Line(long questionId, boolean right, int marks, int got) { }
    public record Result(int score, int total, BigDecimal percent, boolean passed, List<Line> lines) { }

    public static Result grade(List<Question> questions, Map<Long, Set<Long>> answers, int passPercent) {
        int score = 0, total = 0; List<Line> lines = new ArrayList<>();
        for (Question q : questions) {
            Set<Long> given = answers == null ? Set.of() : answers.getOrDefault(q.id(), Set.of());
            boolean right = !given.isEmpty() && given.equals(q.correct()) && ("MULTI".equals(q.type()) || given.size() == 1);
            int got = right ? q.marks() : 0; score += got; total += q.marks(); lines.add(new Line(q.id(), right, q.marks(), got));
        }
        BigDecimal pct = total == 0 ? BigDecimal.ZERO : BigDecimal.valueOf(score).multiply(BigDecimal.valueOf(100)).divide(BigDecimal.valueOf(total), 2, RoundingMode.HALF_UP);
        return new Result(score, total, pct, total > 0 && pct.compareTo(BigDecimal.valueOf(passPercent)) >= 0, lines);
    }

    /** Status of an assignment after an attempt: passed, failed for good (no attempts left) or still going. */
    public static String statusAfter(boolean passed, int attemptsUsed, int maxAttempts) {
        if (passed) return "PASSED";
        return maxAttempts > 0 && attemptsUsed >= maxAttempts ? "FAILED" : "IN_PROGRESS";
    }
}
