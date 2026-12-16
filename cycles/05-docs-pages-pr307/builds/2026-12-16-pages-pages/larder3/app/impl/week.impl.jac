impl recipe_of(p: PlanEntry) -> Recipe | None {
    found = [p ->:Cooks:->];
    if len(found) == 0 {
        return None;
    }
    return found[0];
}

impl week_plan -> list[PlanEntryView] {
    out: list[PlanEntryView] = [];
    for p in my_plan() {
        r = recipe_of(p);
        if r is None {
            continue;
        }
        out.append(
            PlanEntryView(
                id=jid(p),
                day=p.day,
                recipe_id=jid(r),
                recipe_name=r.name,
                servings=p.servings,
                cost=p.servings * per_serving(r),
            ),
        );
    }
    return sorted(out, key=lambda (v: PlanEntryView) -> int { v.day });
}

impl plan_meal(day: int, recipe_id: str, servings: float) -> Outcome {
    if day < 0 or day > 6 {
        return Outcome(ok=False, error="Pick a day of the week.");
    }
    if servings <= 0 {
        return Outcome(ok=False, error="Servings must be more than 0.");
    }
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    meal = PlanEntry(day=day, servings=servings);
    root ++> meal;
    meal +>:Cooks:+> r;
    return Outcome(ok=True, id=jid(meal));
}

impl update_meal(entry_id: str, servings: float) -> Outcome {
    p = find_entry(entry_id);
    if p is None {
        return Outcome(ok=False, error="That meal is not on your plan.");
    }
    if servings <= 0 {
        return Outcome(ok=False, error="Servings must be more than 0.");
    }
    p.servings = servings;
    return Outcome(ok=True, id=entry_id);
}

impl remove_meal(entry_id: str) -> Outcome {
    p = find_entry(entry_id);
    if p is None {
        return Outcome(ok=False, error="That meal is not on your plan.");
    }
    remove(p);
    return Outcome(ok=True, id=entry_id);
}

impl clear_week -> Outcome {
    for p in my_plan() {
        remove(p);
    }
    return Outcome(ok=True);
}

impl shopping_list -> ShoppingList {
    totals: dict[str, float] = {};
    dishes: dict[str, list[str]] = {};
    meals = 0;
    for p in my_plan() {
        r = recipe_of(p);
        if r is None {
            continue;
        }
        meals += 1;
        for (k, v) in needs_of(r, p.servings, []).items() {
            totals[k] = totals.get(k, 0.0) + v;
            seen = dishes.get(k, []);
            if r.name not in seen {
                dishes[k] = seen + [r.name];
            }
        }
    }
    lines: list[ShoppingLine] = [];
    total = 0.0;
    for i in my_ingredients() {
        k = jid(i);
        if k not in totals {
            continue;
        }
        cost = totals[k] * i.price;
        total += cost;
        lines.append(
            ShoppingLine(
                ingredient_id=k,
                name=i.name,
                unit=i.unit,
                qty=totals[k],
                cost=cost,
                dishes=dishes[k],
            ),
        );
    }
    lines = sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() });
    return ShoppingList(lines=lines, total=total, meals=meals);
}
