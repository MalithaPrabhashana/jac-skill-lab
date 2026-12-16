impl find_entry(id: str) -> PlanEntry | None {
    for p in [root --> [?:PlanEntry]] {
        if jid(p) == id {
            return p;
        }
    }
    return None;
}

impl planned_recipe(p: PlanEntry) -> Recipe | None {
    found = [p ->:Planned:->];
    if len(found) == 0 {
        return None;
    }
    return found[0];
}

impl expand(
    r: Recipe, factor: float, dish: str, into: dict[str, ShoppingItem], visiting: set[str]
) {
    rid = jid(r);
    if rid in visiting {
        return;
    }
    visiting.add(rid);
    for i in [r ->:UsesIngredient:->] {
        q = ingredient_quantity(r, i) * factor;
        key = jid(i);
        if key not in into {
            into[key] = ShoppingItem(
                id=key, name=i.name, unit=i.unit, quantity=0.0, cost=0.0, dishes=[]
            );
        }
        item = into[key];
        item.quantity = item.quantity + q;
        item.cost = item.cost + q * i.price;
        if dish not in item.dishes {
            item.dishes = item.dishes + [dish];
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        expand(
            sub, factor * recipe_servings_used(r, sub) / max(sub.servings, 1), dish, into, visiting
        );
    }
    visiting.remove(rid);
}

impl week_plan -> list[PlanEntryView] {
    memo: dict[str, float] = {};
    out: list[PlanEntryView] = [];
    for p in [root --> [?:PlanEntry]] {
        r = planned_recipe(p);
        if r is not None {
            cost = total_cost(r, memo, set()) * p.servings / max(r.servings, 1);
            out.append(
                PlanEntryView(
                    id=jid(p),
                    day=p.day,
                    recipe_id=jid(r),
                    recipe_name=r.name,
                    servings=p.servings,
                    cost=cost,
                ),
            );
        }
    }
    return sorted(
        out, key=lambda (v: PlanEntryView) -> int { DAYS.index(v.day) if v.day in DAYS else 7 }
    );
}

impl add_to_plan(day: str, recipe_id: str, servings: float) -> Outcome {
    if day not in DAYS {
        return refused("Pick a day of the week.");
    }
    if not (servings > 0.0) {
        return refused("Plan at least some servings.");
    }
    r = find_recipe(recipe_id);
    if r is None {
        return refused("Pick one of your recipes.");
    }
    p = root ++> PlanEntry(day=day, servings=servings);
    p +>:Planned:+> r;
    return done(jid(p));
}

impl update_plan_entry(id: str, servings: float) -> Outcome {
    p = find_entry(id);
    if p is None {
        return refused("That plan entry is gone.");
    }
    if not (servings > 0.0) {
        return refused("Plan at least some servings.");
    }
    p.servings = servings;
    return done(id);
}

impl remove_from_plan(id: str) -> Outcome {
    p = find_entry(id);
    if p is None {
        return refused("That plan entry is gone.");
    }
    remove(p);
    return done(id);
}

impl clear_plan -> Outcome {
    for p in [root --> [?:PlanEntry]] {
        remove(p);
    }
    return done();
}

impl shopping_list -> ShoppingList {
    into: dict[str, ShoppingItem] = {};
    planned = 0;
    for p in [root --> [?:PlanEntry]] {
        r = planned_recipe(p);
        if r is not None {
            planned += 1;
            expand(r, p.servings / max(r.servings, 1), r.name, into, set());
        }
    }
    items = sorted(list(into.values()), key=lambda (i: ShoppingItem) -> str { i.name.lower() });
    return ShoppingList(items=items, total=sum([i.cost for i in items]), planned=planned);
}
