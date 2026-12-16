impl week -> list[PlanDay] {
    out: list[PlanDay] = [];
    for called in DAYS {
        entries: list[PlanEntry] = [];
        found = [root --> [?:Day, name == called]];
        if len(found) > 0 {
            for u in planned_uses(found[0]) {
                entries.append(
                    PlanEntry(
                        id=jid(u.link),
                        recipe_id=jid(u.item),
                        recipe=u.item.name,
                        servings=u.link.servings,
                        cost=u.link.servings * serving_cost(u.item),
                        allergens=deep_allergens(u.item),
                    ),
                );
            }
        }
        out.append(PlanDay(day=called, entries=entries, cost=sum([e.cost for e in entries])));
    }
    return out;
}

impl find_planned(id: str) -> PlannedUse {
    for d in [root --> [?:Day]] {
        for u in planned_uses(d) {
            if jid(u.link) == id {
                return u;
            }
        }
    }
    raise RemoteRejected(detail="That dish is no longer on your plan.");
}

impl checked_servings(servings: float) -> float {
    if not (servings > 0) or servings > 1000 {
        raise RemoteRejected(detail="Plan between a fraction of a serving and 1000 servings.");
    }
    return servings;
}

impl get_plan -> list[PlanDay] {
    return week();
}

impl plan_recipe(day: str, recipe_id: str, servings: float) -> list[PlanDay] {
    if day not in DAYS {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    r = my_recipe(recipe_id);
    d = day_node(day);
    d +>:Planned(servings=checked_servings(servings)):+> r;
    return week();
}

impl change_planned(id: str, servings: float) -> list[PlanDay] {
    u = find_planned(id);
    u.link.servings = checked_servings(servings);
    return week();
}

impl unplan(id: str) -> list[PlanDay] {
    u = find_planned(id);
    gone = u.link;
    del gone;
    return week();
}

impl clear_plan -> list[PlanDay] {
    for d in [root --> [?:Day]] {
        for u in planned_uses(d) {
            gone = u.link;
            del gone;
        }
    }
    return week();
}

impl shopping_list -> ShoppingList {
    into: dict[str, Need] = {};
    planned = 0;
    for d in [root --> [?:Day]] {
        for u in planned_uses(d) {
            planned += 1;
            expand_into(u.item, u.link.servings / max(u.item.servings, 1), into);
        }
    }
    lines = [
        ShoppingLine(
            id=jid(n.item),
            name=n.item.name,
            qty=n.qty,
            unit=n.item.unit,
            cost=n.qty * n.item.price,
            allergens=[a for a in ALLERGENS if a in n.item.allergens],
        )
        for n in into.values()
    ];
    lines = sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() });
    return ShoppingList(lines=lines, total=sum([l.cost for l in lines]), planned=planned);
}
