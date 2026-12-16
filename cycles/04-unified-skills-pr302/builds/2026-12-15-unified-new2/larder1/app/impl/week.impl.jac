impl plan_items -> list[PlanItem] {
    items = [root --> [?:PlanItem]];
    return sorted(
        items, key=lambda (p: PlanItem) -> int { DAYS.index(p.day) if p.day in DAYS else 7 }
    );
}

impl find_plan_item(id: str) -> PlanItem {
    for p in [root --> [?:PlanItem]] {
        if jid(p) == id {
            return p;
        }
    }
    raise RemoteRejected(detail="That entry is not in your plan.");
}

impl clean_plan_servings(servings: float) -> float {
    if servings <= 0 or servings > 1000 {
        raise RemoteRejected(detail="Plan between 0 and 1000 servings.");
    }
    return servings;
}

impl plan_view -> list[PlanEntry] {
    out: list[PlanEntry] = [];
    for p in plan_items() {
        cooked = [p ->:Cooks:->];
        if cooked {
            r: Recipe = cooked[0];
            out.append(
                PlanEntry(
                    id=jid(p),
                    day=p.day,
                    recipe_id=jid(r),
                    recipe=r.name,
                    servings=p.servings,
                    cost=p.servings * total_cost(r) / r.servings,
                ),
            );
        }
    }
    return out;
}

impl expand(
    r: Recipe,
    batches: float,
    need: dict[str, float],
    found: dict[str, Ingredient],
    users: dict[str, list[str]],
    dish: str,
) {
    for link in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [link -->][0];
        key = jid(i);
        found[key] = i;
        need[key] = need.get(key, 0.0) + link.qty * batches;
        if key not in users {
            users[key] = [];
        }
        if dish not in users[key] {
            users[key].append(dish);
        }
    }
    for nested in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [nested -->][0];
        expand(sub, batches * nested.qty / sub.servings, need, found, users, dish);
    }
}

impl list_plan -> list[PlanEntry] {
    return plan_view();
}

impl add_to_plan(day: str, recipe_id: str, servings: float) -> list[PlanEntry] {
    if day not in DAYS {
        raise RemoteRejected(detail="Choose a day of the week.");
    }
    r = find_recipe(recipe_id);
    p = root ++> PlanItem(day=day, servings=clean_plan_servings(servings));
    p +>:Cooks:+> r;
    return plan_view();
}

impl change_plan_servings(id: str, servings: float) -> list[PlanEntry] {
    p = find_plan_item(id);
    p.servings = clean_plan_servings(servings);
    return plan_view();
}

impl remove_from_plan(id: str) -> list[PlanEntry] {
    p = find_plan_item(id);
    del p;
    return plan_view();
}

impl clear_plan -> list[PlanEntry] {
    for p in [root --> [?:PlanItem]] {
        del p;
    }
    return [];
}

impl shopping_list -> ShoppingList {
    need: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    users: dict[str, list[str]] = {};
    planned = 0;
    for p in plan_items() {
        cooked = [p ->:Cooks:->];
        if cooked {
            r: Recipe = cooked[0];
            planned += 1;
            expand(r, p.servings / r.servings, need, found, users, r.name);
        }
    }
    lines: list[ShoppingLine] = [];
    for (key, qty) in need.items() {
        i = found[key];
        lines.append(
            ShoppingLine(
                id=key,
                name=i.name,
                unit=i.unit,
                qty=qty,
                price=i.price,
                cost=qty * i.price,
                allergens=i.allergens,
                for_recipes=users[key],
            ),
        );
    }
    lines = sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() });
    return ShoppingList(lines=lines, total=sum([l.cost for l in lines]), planned=planned);
}
