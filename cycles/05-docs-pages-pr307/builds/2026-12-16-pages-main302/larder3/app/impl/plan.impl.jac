impl meals -> list[Meal] {
    kept: list[Meal] = [];
    for m in [root --> [?:Meal]] {
        if len([m ->:Cooks:->]) == 0 {
            remove(m);
        } else {
            kept.append(m);
        }
    }
    return kept;
}

impl find_meal(id: str) -> Meal {
    for m in [root --> [?:Meal]] {
        if jid(m) == id {
            return m;
        }
    }
    raise RemoteRejected(detail="That meal is not on your plan.");
}

impl plan_view -> PlanView {
    totals = Rollup();
    days: list[DayView] = [];
    total = 0.0;
    planned = meals();
    for day in DAYS {
        shown: list[MealView] = [];
        for m in planned {
            if m.day != day {
                continue;
            }
            r = [m ->:Cooks:->][0];
            r spawn totals;
            cost = totals.cost[jid(r)] * m.servings / max(r.servings, 1);
            total += cost;
            shown.append(
                MealView(id=jid(m), recipe_id=jid(r), recipe=r.name, servings=m.servings, cost=cost)
            );
        }
        days.append(DayView(day=day, meals=shown));
    }
    return PlanView(days=days, total=total);
}

impl get_plan -> PlanView {
    return plan_view();
}

impl plan_meal(day: str, recipe_id: str, servings: float) -> PlanView {
    if day not in DAYS {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    if not servings > 0 {
        raise RemoteRejected(detail="The number of servings must be more than zero.");
    }
    r = find_recipe(recipe_id);
    root ++> Meal(day=day, servings=servings) +>:Cooks:+> r;
    return plan_view();
}

impl change_meal(id: str, servings: float) -> PlanView {
    if not servings > 0 {
        raise RemoteRejected(detail="The number of servings must be more than zero.");
    }
    find_meal(id).servings = servings;
    return plan_view();
}

impl drop_meal(id: str) -> PlanView {
    remove(find_meal(id));
    return plan_view();
}

impl clear_plan -> PlanView {
    for m in [root --> [?:Meal]] {
        remove(m);
    }
    return plan_view();
}

impl shopping_list -> ShoppingList {
    totals = Rollup();
    qty: dict[str, float] = {};
    used_for: dict[str, list[str]] = {};
    planned = meals();
    for m in planned {
        r = [m ->:Cooks:->][0];
        r spawn totals;
        share = m.servings / max(r.servings, 1);
        for (ik, q) in totals.needs[jid(r)].items() {
            qty[ik] = qty.get(ik, 0.0) + q * share;
            if r.name not in used_for.get(ik, []) {
                used_for[ik] = used_for.get(ik, []) + [r.name];
            }
        }
    }
    lines: list[ShoppingLine] = [];
    for i in ingredients() {
        ik = jid(i);
        if ik in qty {
            lines.append(
                ShoppingLine(
                    id=ik,
                    name=i.name,
                    unit=i.unit,
                    qty=qty[ik],
                    cost=qty[ik] * i.price,
                    recipes=used_for[ik],
                ),
            );
        }
    }
    return ShoppingList(lines=lines, total=sum([l.cost for l in lines]), meals=len(planned));
}
