package in.opt.sfa.tenant.transfer;

import static org.junit.jupiter.api.Assertions.*;

import in.opt.sfa.tenant.transfer.TransferRules.*;
import java.util.*;
import org.junit.jupiter.api.Test;

class TransferRulesTest {
    private static final Map<Long, Ar> AREAS = Map.of(1L, new Ar(1, "A", false), 2L, new Ar(2, "A", false), 3L, new Ar(3, "A", true), 4L, new Ar(4, "C", false));

    private static Plan plan(String mode, List<Cl> mine, Map<Long, Integer> others, Set<Long> types, Set<Long> scope) { return TransferRules.plan(mode, "A", mine, others, AREAS, types, scope, true, false); }

    @Test void allClientsOfTheAreaGoSoTheAreaMoves() {
        Plan p = plan("TRANSFER", List.of(new Cl(10, 1L, true, 4), new Cl(11, 1L, true, 5), new Cl(12, 1L, true, 6)), Map.of(), Set.of(), null);
        assertEquals(Set.of(10L, 11L, 12L), p.selected()); assertEquals(TransferRules.Act.MOVE, p.areas().get(1L));
    }

    @Test void oneActiveClientStaysSoTheAreaIsCopiedNotMoved() {
        Plan p = plan("TRANSFER", List.of(new Cl(10, 1L, true, 4), new Cl(11, 1L, true, 5)), Map.of(), Set.of(5L), null);   // only retailers go; the doctor stays
        assertEquals(Set.of(11L), p.selected()); assertEquals(TransferRules.Act.CLONE, p.areas().get(1L));
    }

    @Test void anInactiveClientThatStaysDoesNotBlockTheMoveAndFollowsTheArea() {
        Plan p = plan("TRANSFER", List.of(new Cl(10, 1L, true, 4), new Cl(11, 1L, false, 4)), Map.of(), Set.of(), null);   // inactive clients are not taken by default
        assertEquals(Set.of(10L), p.selected()); assertEquals(TransferRules.Act.MOVE, p.areas().get(1L)); assertEquals(Set.of(11L), p.followers());
    }

    @Test void anActiveClientOfAnotherEmployeeKeepsTheAreaWhereItIs() {
        Plan p = plan("TRANSFER", List.of(new Cl(10, 1L, true, 4)), Map.of(1L, 1), Set.of(), null);
        assertEquals(TransferRules.Act.CLONE, p.areas().get(1L));
    }

    @Test void aCopyNeverMovesTheArea() {
        Plan p = plan("COPY", List.of(new Cl(10, 1L, true, 4)), Map.of(), Set.of(), null);
        assertEquals(TransferRules.Act.CLONE, p.areas().get(1L));
    }

    @Test void aHomeAreaIsNeverMovedOrCopied() {
        Plan p = plan("TRANSFER", List.of(new Cl(10, 3L, true, 4)), Map.of(), Set.of(), null);
        assertEquals(TransferRules.Act.HOME, p.areas().get(3L));
    }

    @Test void anAreaOfSomebodyElseIsCopiedForTheNewEmployee() {
        Plan p = plan("TRANSFER", List.of(new Cl(10, 4L, true, 4)), Map.of(), Set.of(), null);
        assertEquals(TransferRules.Act.CLONE, p.areas().get(4L));
    }

    @Test void onlyTheChosenAreasAndAnEmptyOwnAreaCanMove() {
        Plan p = plan("TRANSFER", List.of(new Cl(10, 1L, true, 4)), Map.of(), Set.of(), Set.of(2L));   // area 2 has no client: it goes alone; the client of area 1 stays
        assertTrue(p.selected().isEmpty()); assertEquals(TransferRules.Act.MOVE, p.areas().get(2L)); assertNull(p.areas().get(1L));
    }

    @Test void clientsWithoutAnAreaCanBeLeftOut() {
        Plan p = TransferRules.plan("TRANSFER", "A", List.of(new Cl(10, null, true, 4)), Map.of(), AREAS, Set.of(), null, false, false);
        assertTrue(p.selected().isEmpty());
    }
}
