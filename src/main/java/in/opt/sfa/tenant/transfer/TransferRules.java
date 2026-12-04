package in.opt.sfa.tenant.transfer;

import java.util.*;

/**
 * The rules of a transfer / copy, without a database. Which clients go, and what happens to each area:
 * - MOVE   the area itself goes to the new employee (only in a transfer, only an area of the from-employee, never a home area, and only when NO active client - of anybody - stays in it);
 * - CLONE  the new employee gets an area of the same name (an existing one of that name is reused) and the clients are put into it;
 * - HOME   the area is the starting point (home) of the from-employee: the clients go to the home area of the new employee.
 */
public final class TransferRules {
    private TransferRules() { }

    public record Cl(long id, Long areaId, boolean active, long typeId) { }
    public record Ar(long id, String owner, boolean home) { }
    public enum Act { MOVE, CLONE, HOME }

    /** selected = clients to transfer / copy; followers = clients that stay with a moving area (they are moved with it, so none points into an area of somebody else). */
    public record Plan(Set<Long> selected, Set<Long> followers, Map<Long, Act> areas) { }

    /**
     * @param mine            every client of the from-employee
     * @param othersActive    active clients of OTHER employees per area id
     * @param areas           the areas that matter (areas of the clients and the areas of the from-employee)
     * @param types           client type ids to take (empty = every type)
     * @param areaScope       area ids to take (null = every area)
     * @param includeNoArea   take the clients that have no area
     * @param includeInactive take inactive clients too
     */
    public static Plan plan(String mode, String from, List<Cl> mine, Map<Long, Integer> othersActive, Map<Long, Ar> areas, Set<Long> types, Set<Long> areaScope, boolean includeNoArea, boolean includeInactive) {
        Set<Long> sel = new LinkedHashSet<>();
        for (Cl c : mine) {
            if (!types.isEmpty() && !types.contains(c.typeId())) continue;
            if (!includeInactive && !c.active()) continue;
            if (c.areaId() == null ? !includeNoArea : (areaScope != null && !areaScope.contains(c.areaId()))) continue;
            sel.add(c.id());
        }
        Set<Long> candidates = new LinkedHashSet<>();
        for (Cl c : mine) if (sel.contains(c.id()) && c.areaId() != null) candidates.add(c.areaId());
        for (Ar a : areas.values()) if (from.equals(a.owner()) && (areaScope == null || areaScope.contains(a.id()))) candidates.add(a.id());   // an area of his own with no client in it can go too
        Map<Long, Act> acts = new LinkedHashMap<>(); Set<Long> follow = new LinkedHashSet<>();
        for (Long id : candidates) {
            Ar a = areas.get(id); if (a == null) continue;
            boolean hasSelected = mine.stream().anyMatch(c -> id.equals(c.areaId()) && sel.contains(c.id()));
            if (a.home()) { if (hasSelected) acts.put(id, Act.HOME); continue; }
            int remaining = othersActive.getOrDefault(id, 0);
            for (Cl c : mine) if (id.equals(c.areaId()) && c.active() && !sel.contains(c.id())) remaining++;
            boolean moves = "TRANSFER".equals(mode) && from.equals(a.owner()) && remaining == 0;
            if (moves) { acts.put(id, Act.MOVE); for (Cl c : mine) if (id.equals(c.areaId()) && !sel.contains(c.id())) follow.add(c.id()); }
            else if (hasSelected) acts.put(id, Act.CLONE);
        }
        return new Plan(sel, follow, acts);
    }
}
