impl my_entries -> list[PlanEntry] {
    return [root --> [?:PlanEntry]];
}

impl recipe_of(p: PlanEntry) -> Recipe | None {
    found = [p ->:Planned:->];
    return found[0] if len(found) > 0 else None;
}

impl entry_view(p: PlanEntry, r: Recipe) -> PlanEntryView {
    return PlanEntryView(
        id=jid(p),
        day=p.day,
        recipe_id=jid(r),
        recipe_name=r.name,
        servings=p.servings,
        cost=p.servings * serving_cost(r, {}),
        allergens=allergens_of(r),
    );
}

impl expand(
    r: Recipe, servings: float, dish: str, totals: dict[str, float], dishes: dict[str, list[str]]
) {
    factor = servings / max(r.servings, 1);
    for i in [r ->:UsesIngredient:->] {
        key = jid(i);
        for e in [edge r ->:UsesIngredient:-> i] {
            totals[key] = totals.get(key, 0.0) + e.qty * factor;
        }
        if key not in dishes {
            dishes[key] = [];
        }
        if dish not in dishes[key] {
            dishes[key].append(dish);
        }
    }
    for s in [r ->:UsesRecipe:->] {
        for f in [edge r ->:UsesRecipe:-> s] {
            expand(s, f.qty * factor, dish, totals, dishes);
        }
    }
}

impl get_plan -> list[PlanEntryView] {
    views: list[PlanEntryView] = [];
    for p in my_entries() {
        r = recipe_of(p);
        if r is None {
            del p;
            continue;
        }
        views.append(entry_view(p, r));
    }
    return sorted(
        views,
        key=lambda (v: PlanEntryView) -> str {
            str(DAYS.index(v.day) if v.day in DAYS else 9) + v.recipe_name.lower()
        },
    );
}

impl add_to_plan(day: str, recipe_id: str, servings: int) -> list[PlanEntryView] {
    if day not in DAYS {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    if servings < 1 or servings > 1000 {
        raise RemoteRejected(detail="Servings must be between 1 and 1000.");
    }
    r = find_recipe(recipe_id);
    if r is None {
        raise RemoteRejected(detail="That recipe isn't in your larder.");
    }
    for p in my_entries() {
        q = recipe_of(p);
        if p.day == day and q is not None and jid(q) == recipe_id {
            p.servings = p.servings + servings;
            return get_plan();
        }
    }
    planned = root ++> PlanEntry(day=day, servings=servings);
    planned +>:Planned:+> r;
    return get_plan();
}

impl set_plan_servings(entry_id: str, servings: int) -> list[PlanEntryView] {
    if servings < 1 or servings > 1000 {
        raise RemoteRejected(detail="Servings must be between 1 and 1000.");
    }
    for p in my_entries() {
        if jid(p) == entry_id {
            p.servings = servings;
        }
    }
    return get_plan();
}

impl remove_from_plan(entry_id: str) -> list[PlanEntryView] {
    for p in my_entries() {
        if jid(p) == entry_id {
            del p;
        }
    }
    return get_plan();
}

impl clear_plan -> list[PlanEntryView] {
    for p in my_entries() {
        del p;
    }
    return [];
}

impl shopping_list -> ShoppingList {
    totals: dict[str, float] = {};
    dishes: dict[str, list[str]] = {};
    meals = 0;
    for p in my_entries() {
        r = recipe_of(p);
        if r is None {
            continue;
        }
        meals += 1;
        expand(r, float(p.servings), r.name, totals, dishes);
    }
    lines: list[ShoppingLine] = [];
    total = 0.0;
    for i in my_ingredients() {
        key = jid(i);
        if key not in totals {
            continue;
        }
        amount = totals[key];
        cost = amount * i.price;
        total += cost;
        lines.append(
            ShoppingLine(
                ingredient_id=key,
                name=i.name,
                unit=i.unit,
                qty=amount,
                price=i.price,
                cost=cost,
                dishes=sorted(dishes.get(key, [])),
            ),
        );
    }
    lines = sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() });
    return ShoppingList(lines=lines, total=total, meals=meals);
}
