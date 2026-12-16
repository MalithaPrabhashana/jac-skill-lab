impl my_week -> Week {
    found = [root --> [?:Week]];
    if len(found) > 0 {
        return found[0];
    }
    return root ++> Week();
}

impl week_plan(w: Week) -> WeekPlan {
    memo: dict[str, float] = {};
    entries: list[PlanEntry] = [];
    for e in [edge w ->:Planned:->] {
        r: Recipe = [e -->][0];
        entries.append(
            PlanEntry(
                id=jid(e),
                day=e.day,
                recipe_id=jid(r),
                recipe_name=r.name,
                servings=e.servings,
                cost=e.servings * serving_cost(r, memo),
            ),
        );
    }
    entries = sorted(
        entries, key=lambda (p: PlanEntry) -> str { f"{p.day}{p.recipe_name.lower()}" }
    );
    return WeekPlan(entries=entries, total_cost=sum([p.cost for p in entries]));
}

impl expand(r: Recipe, batches: float, dish: str, needs: dict[str, Need]) {
    for e in [edge r ->:UsesIngredient:->] {
        ing: Ingredient = [e -->][0];
        key = jid(ing);
        if key not in needs {
            needs[key] = Need(ingredient=ing);
        }
        need = needs[key];
        need.quantity += e.qty * batches;
        if dish not in need.dishes {
            need.dishes.append(dish);
        }
    }
    for u in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [u -->][0];
        expand(sub, batches * u.servings / max(sub.servings, 1), dish, needs);
    }
}

impl get_week -> WeekPlan {
    return week_plan(my_week());
}

impl plan_meal(day: int, recipe_id: str, servings: float) -> WeekPlan {
    if day < 0 or day > 6 {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    if servings <= 0 {
        raise RemoteRejected(detail="Plan at least some servings.");
    }
    r = find_recipe(recipe_id);
    w = my_week();
    w +>:Planned(day=day, servings=servings):+> r;
    return week_plan(w);
}

impl unplan_meal(entry_id: str) -> WeekPlan {
    w = my_week();
    for e in [edge w ->:Planned:->] {
        if jid(e) == entry_id {
            del e;
            return week_plan(w);
        }
    }
    raise RemoteRejected(detail="That meal isn't on your plan.");
}

impl clear_week -> WeekPlan {
    w = my_week();
    for r in [w ->:Planned:->] {
        w del ->:Planned:-> r;
    }
    return week_plan(w);
}

impl shopping_list -> ShoppingList {
    w = my_week();
    needs: dict[str, Need] = {};
    meals = 0;
    for e in [edge w ->:Planned:->] {
        r: Recipe = [e -->][0];
        meals += 1;
        expand(r, e.servings / max(r.servings, 1), r.name, needs);
    }
    lines = [
        ShoppingLine(
            ingredient_id=jid(n.ingredient),
            name=n.ingredient.name,
            unit=n.ingredient.unit,
            quantity=n.quantity,
            cost=n.quantity * n.ingredient.price,
            dishes=n.dishes,
        )
        for n in needs.values()
    ];
    lines = sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() });
    return ShoppingList(lines=lines, total_cost=sum([l.cost for l in lines]), meals=meals);
}
