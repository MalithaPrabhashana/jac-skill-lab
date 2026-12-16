impl own_entry(id: str) -> PlanEntry {
    for p in [root --> [?:PlanEntry]] {
        if jid(p) == id {
            return p;
        }
    }
    raise RemoteRejected(detail="That meal is not on your plan.");
}

impl checked_day(day: int) -> int {
    if day < 0 or day > 6 {
        raise RemoteRejected(detail="Pick a day from Monday to Sunday.");
    }
    return day;
}

impl planned -> list[PlanEntry] {
    kept: list[PlanEntry] = [];
    for p in [root --> [?:PlanEntry]] {
        if len([p ->:Plans:->]) == 0 {
            del p;
        } else {
            kept.append(p);
        }
    }
    return kept;
}

impl expand(
    r: Recipe,
    servings: float,
    dish: str,
    need: dict[str, float],
    found: dict[str, Ingredient],
    used: dict[str, list[str]],
) {
    factor = servings / max(r.servings, 1);
    for (e, ing) in zip([edge r ->:UsesIngredient:->], [r ->:UsesIngredient:->]) {
        k = jid(ing);
        need[k] = need.get(k, 0.0) + e.qty * factor;
        found[k] = ing;
        dishes = used.get(k, []);
        if dish not in dishes {
            used[k] = dishes + [dish];
        }
    }
    for (link, sub) in zip([edge r ->:UsesRecipe:->], [r ->:UsesRecipe:->]) {
        expand(sub, link.qty * factor, dish, need, found, used);
    }
}

impl week_plan -> WeekPlan {
    costs: dict[str, float] = {};
    days = [PlanDay(day=n, name=DAYS[n], items=[], cost=0.0) for n in range(7)];
    total = 0.0;
    meals = 0;
    for p in planned() {
        r = [p ->:Plans:->][0];
        cost = recipe_cost(r, costs) * p.servings / max(r.servings, 1);
        d = days[p.day];
        d.items.append(
            PlanItem(
                id=jid(p), recipe_id=jid(r), recipe_name=r.name, servings=p.servings, cost=cost
            ),
        );
        d.cost += cost;
        total += cost;
        meals += 1;
    }
    for d in days {
        d.items = sorted(d.items, key=lambda (x: PlanItem) -> str { x.recipe_name.lower() });
    }
    return WeekPlan(days=days, total_cost=total, meals=meals);
}

impl add_to_plan(day: int, recipe_id: str, servings: int) -> WeekPlan {
    when = checked_day(day);
    r = own_recipe(recipe_id);
    count = checked_servings(servings);
    meal = root ++> PlanEntry(day=when, servings=count);
    meal +>:Plans:+> r;
    return week_plan();
}

impl change_plan_entry(id: str, day: int, servings: int) -> WeekPlan {
    p = own_entry(id);
    p.day = checked_day(day);
    p.servings = checked_servings(servings);
    return week_plan();
}

impl remove_from_plan(id: str) -> WeekPlan {
    p = own_entry(id);
    del p;
    return week_plan();
}

impl clear_plan -> WeekPlan {
    for p in [root --> [?:PlanEntry]] {
        del p;
    }
    return week_plan();
}

impl shopping_list -> ShoppingList {
    need: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    used: dict[str, list[str]] = {};
    meals = 0;
    for p in planned() {
        r = [p ->:Plans:->][0];
        expand(r, float(p.servings), r.name, need, found, used);
        meals += 1;
    }
    lines: list[ShoppingLine] = [];
    total = 0.0;
    for (k, qty) in need.items() {
        ing = found[k];
        cost = qty * ing.price;
        total += cost;
        lines.append(
            ShoppingLine(
                id=k,
                name=ing.name,
                unit=ing.unit,
                qty=qty,
                cost=cost,
                allergens=list(ing.allergens),
                used_for=sorted(used.get(k, [])),
            ),
        );
    }
    return ShoppingList(
        lines=sorted(lines, key=lambda (x: ShoppingLine) -> str { x.name.lower() }),
        total_cost=total,
        meals=meals,
    );
}

impl overview -> Overview {
    w = week_plan();
    return Overview(
        ingredients=len([root --> [?:Ingredient]]),
        recipes=len([root --> [?:Recipe]]),
        meals=w.meals,
        week_cost=w.total_cost,
    );
}
