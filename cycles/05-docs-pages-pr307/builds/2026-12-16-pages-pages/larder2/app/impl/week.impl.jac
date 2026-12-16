impl my_entries -> list[PlanEntry] {
    return [root --> [?:PlanEntry]];
}

impl recipe_of(p: PlanEntry) -> Recipe | None {
    found = [p ->:Planned:->];
    return found[0] if found else None;
}

impl gather(r: Recipe, servings: float, totals: dict[str, float], seen: dict[str, Ingredient]) {
    scale = servings / max(r.servings, 1);
    for e in [edge r ->:Uses:->] {
        for f in [e -->][?:Food] {
            if isinstance(f, Ingredient) {
                k = jid(f);
                seen[k] = f;
                totals[k] = totals.get(k, 0.0) + e.qty * scale;
            } elif isinstance(f, Recipe) {
                gather(f, e.qty * scale, totals, seen);
            }
        }
    }
}

impl list_plan -> list[PlanItem] {
    items: list[PlanItem] = [];
    for p in my_entries() {
        r = recipe_of(p);
        if r is None {
            remove(p);
        } else {
            items.append(
                PlanItem(
                    id=jid(p),
                    day=p.day,
                    recipe_id=jid(r),
                    recipe_name=r.name,
                    servings=p.servings,
                    cost=r.cost_for(p.servings),
                ),
            );
        }
    }
    return sorted(items, key=lambda (x: PlanItem) -> int { DAYS.index(x.day) });
}

impl add_to_plan(day: str, recipe_id: str, servings: float) -> Saved {
    if day not in DAYS {
        return Saved(ok=False, error="Pick a day of the week.");
    }
    if servings <= 0.0 {
        return Saved(ok=False, error="Plan at least some servings.");
    }
    r = find_recipe(recipe_id);
    if r is None {
        return Saved(ok=False, error="Pick one of your recipes.");
    }
    p = root ++> PlanEntry(day=day, servings=servings);
    p +>:Planned:+> r;
    return Saved(ok=True, id=jid(p));
}

impl set_plan_servings(id: str, servings: float) -> Saved {
    if servings <= 0.0 {
        return Saved(ok=False, error="Plan at least some servings.");
    }
    for p in my_entries() {
        if jid(p) == id {
            p.servings = servings;
            return Saved(ok=True, id=id);
        }
    }
    return Saved(ok=False, error="That meal is not in your plan.");
}

impl remove_from_plan(id: str) -> Saved {
    for p in my_entries() {
        if jid(p) == id {
            remove(p);
            return Saved(ok=True, id=id);
        }
    }
    return Saved(ok=False, error="That meal is not in your plan.");
}

impl clear_plan -> Saved {
    for p in my_entries() {
        remove(p);
    }
    return Saved(ok=True);
}

impl shopping_list -> Shopping {
    totals: dict[str, float] = {};
    seen: dict[str, Ingredient] = {};
    meals = 0;
    for p in my_entries() {
        r = recipe_of(p);
        if r is not None {
            meals += 1;
            gather(r, p.servings, totals, seen);
        }
    }
    lines = [
        ShopLine(name=seen[k].name, unit=seen[k].unit, qty=q, cost=seen[k].cost_for(q))
        for (k, q) in totals.items()
    ];
    lines = sorted(lines, key=lambda (x: ShopLine) -> str { x.name.lower() });
    return Shopping(lines=lines, total=sum([l.cost for l in lines]), meals=meals);
}
