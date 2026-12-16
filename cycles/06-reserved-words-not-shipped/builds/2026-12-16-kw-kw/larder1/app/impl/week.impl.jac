impl planned -> list[PlanItem] {
    kept: list[PlanItem] = [];
    for p in [root --> [?:PlanItem]] {
        if len([p ->:Plans:->]) == 0 {
            remove(p);
        } else {
            kept.append(p);
        }
    }
    return kept;
}

impl find_plan_item(id: str) -> PlanItem {
    found = jobj(id);
    if isinstance(found, PlanItem) and found in [root --> [?:PlanItem]] {
        return found;
    }
    raise RemoteRejected(detail="That meal is not in your week plan.");
}

impl check_servings(servings: int) -> int {
    if servings < 1 or servings > 1000 {
        raise RemoteRejected(detail="Servings must be between 1 and 1000.");
    }
    return servings;
}

impl plan_meal(day: str, recipe_id: str, servings: int) -> PlanItem {
    if day not in DAYS {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    r = find_recipe(recipe_id);
    item = root ++> PlanItem(day=day, servings=check_servings(servings));
    item +>:Plans:+> r;
    return item;
}

impl resize_meal(id: str, servings: int) {
    find_plan_item(id).servings = check_servings(servings);
}

impl unplan_meal(id: str) {
    remove(find_plan_item(id));
}

impl clear_plan {
    for p in [root --> [?:PlanItem]] {
        remove(p);
    }
}

impl unplan_recipe(r: Recipe) {
    for p in [r <-:Plans:<-] {
        remove(p);
    }
}

impl shopping_for(items: list[PlanItem]) -> ShoppingList {
    totals: dict[str, float] = {};
    for p in items {
        for r in [p ->:Plans:->] {
            ingredient_totals(r, p.servings / max(r.servings, 1), totals);
        }
    }
    lines: list[ShoppingLine] = [];
    missing: list[str] = [];
    total = 0.0;
    for i in ingredients() {
        key = jid(i);
        if key in totals and totals[key] > 0 {
            cost = totals[key] * i.price;
            total += cost;
            lines.append(
                ShoppingLine(
                    id=key, name=i.name, unit=i.unit, qty=totals[key], price=i.price, cost=cost
                ),
            );
            if i.price == 0 {
                missing.append(i.name);
            }
        }
    }
    return ShoppingList(lines=lines, total=total, unpriced=missing);
}

impl week_view -> WeekView {
    items = planned();
    entries: list[PlanEntry] = [];
    for day in DAYS {
        for p in [x for x in items if x.day == day] {
            for r in [p ->:Plans:->] {
                entries.append(
                    PlanEntry(
                        id=jid(p),
                        day=day,
                        recipe_id=jid(r),
                        recipe_name=r.name,
                        servings=p.servings,
                        cost=per_serving(r) * p.servings,
                    ),
                );
            }
        }
    }
    return WeekView(
        entries=entries,
        shopping=shopping_for(items),
        recipes=[RecipeRef(id=jid(r), name=r.name) for r in recipes()],
    );
}
