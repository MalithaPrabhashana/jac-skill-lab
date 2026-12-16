impl planned_recipe(p: PlanEntry) -> Recipe | None {
    found = [p ->:Cooks:->];
    return found[0] if found else None;
}

impl find_entry(id: str) -> PlanEntry | None {
    for p in [root --> [?:PlanEntry]] {
        if jid(p) == id {
            return p;
        }
    }
    return None;
}

impl expand(
    r: Recipe, batches: float, need: dict[str, float], dish: str, used_by: dict[str, list[str]]
) {
    for ing in [r ->:UsesIngredient:->] {
        key = jid(ing);
        need[key] = need.get(key, 0.0) + ingredient_qty(r, ing) * batches;
        if key not in used_by {
            used_by[key] = [];
        }
        if dish not in used_by[key] {
            used_by[key].append(dish);
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        expand(sub, batches * recipe_servings(r, sub) / max(sub.servings, 1), need, dish, used_by);
    }
}

impl check_servings(servings: float) -> str {
    if servings <= 0.0 or servings > 1000.0 {
        return "Plan between 0.5 and 1000 servings.";
    }
    return "";
}

impl list_plan -> list[PlanItem] {
    costs: dict[str, float] = {};
    items: list[PlanItem] = [];
    for p in [root --> [?:PlanEntry]] {
        r = planned_recipe(p);
        if r is not None {
            items.append(
                PlanItem(
                    id=jid(p),
                    day=p.day,
                    recipe_id=jid(r),
                    recipe_name=r.name,
                    servings=p.servings,
                    cost=p.servings * serving_cost(r, costs),
                ),
            );
        }
    }
    return items;
}

impl add_to_plan(day: int, recipe_id: str, servings: float) -> Outcome {
    if day < 0 or day > 6 {
        return Outcome(ok=False, error="Pick a day of the week.");
    }
    problem = check_servings(servings);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="Pick a recipe from your larder.");
    }
    p = root ++> PlanEntry(day=day, servings=servings);
    p +>:Cooks:+> r;
    return Outcome(id=jid(p));
}

impl set_plan_servings(id: str, servings: float) -> Outcome {
    problem = check_servings(servings);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    p = find_entry(id);
    if p is None {
        return Outcome(ok=False, error="That meal is no longer in your plan.");
    }
    p.servings = servings;
    return Outcome(id=id);
}

impl remove_from_plan(id: str) -> Outcome {
    p = find_entry(id);
    if p is None {
        return Outcome(ok=False, error="That meal is no longer in your plan.");
    }
    remove(p);
    return Outcome(id=id);
}

impl clear_plan -> Outcome {
    for p in [root --> [?:PlanEntry]] {
        remove(p);
    }
    return Outcome();
}

impl shopping_list -> ShoppingList {
    need: dict[str, float] = {};
    used_by: dict[str, list[str]] = {};
    meals = 0;
    for p in [root --> [?:PlanEntry]] {
        r = planned_recipe(p);
        if r is not None {
            meals += 1;
            expand(r, p.servings / max(r.servings, 1), need, r.name, used_by);
        }
    }
    lines: list[ShoppingLine] = [];
    total = 0.0;
    for ing in [root --> [?:Ingredient]] {
        key = jid(ing);
        if key in need and need[key] > 0.0 {
            cost = need[key] * ing.price;
            total += cost;
            lines.append(
                ShoppingLine(
                    id=key,
                    name=ing.name,
                    unit=ing.unit,
                    qty=need[key],
                    cost=cost,
                    recipes=sorted(used_by[key]),
                ),
            );
        }
    }
    return ShoppingList(
        lines=sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() }),
        total=total,
        meals=meals,
    );
}
