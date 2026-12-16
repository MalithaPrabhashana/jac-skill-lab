impl find_entry(id: str) -> PlanEntry | None {
    for p in [root --> [?:PlanEntry]] {
        if jid(p) == id {
            return p;
        }
    }
    return None;
}

impl entry_recipe(p: PlanEntry) -> Recipe | None {
    found = [p ->:Plans:->];
    return found[0] if len(found) > 0 else None;
}

impl list_plan -> list[PlanItem] {
    out: list[PlanItem] = [];
    for p in [root --> [?:PlanEntry]] {
        r = entry_recipe(p);
        if r is not None {
            out.append(
                PlanItem(
                    id=jid(p),
                    day=p.day,
                    recipe_id=jid(r),
                    recipe_name=r.name,
                    servings=p.servings,
                    cost=p.servings * serving_cost(r),
                ),
            );
        }
    }
    return out;
}

impl add_to_plan(day: str, recipe_id: str, servings: float) -> Outcome {
    if day not in DAYS {
        return Outcome(ok=False, error="Pick a day of the week.");
    }
    if servings <= 0.0 {
        return Outcome(ok=False, error="Servings must be more than zero.");
    }
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not in your collection.");
    }
    p = root ++> PlanEntry(day=day, servings=servings);
    p +>:Plans:+> r;
    return Outcome(ok=True, id=jid(p));
}

impl set_plan_servings(id: str, servings: float) -> Outcome {
    if servings <= 0.0 {
        return Outcome(ok=False, error="Servings must be more than zero.");
    }
    p = find_entry(id);
    if p is None {
        return Outcome(ok=False, error="That meal is not on your plan.");
    }
    p.servings = servings;
    return Outcome(ok=True, id=id);
}

impl remove_from_plan(id: str) -> Outcome {
    p = find_entry(id);
    if p is None {
        return Outcome(ok=False, error="That meal is not on your plan.");
    }
    remove(p);
    return Outcome(ok=True, id=id);
}

impl clear_plan -> Outcome {
    for p in [root --> [?:PlanEntry]] {
        remove(p);
    }
    return Outcome(ok=True);
}

impl shopping_list -> ShoppingList {
    need: dict[str, float] = {};
    meals = 0;
    for p in [root --> [?:PlanEntry]] {
        r = entry_recipe(p);
        if r is not None {
            meals += 1;
            expand(r, p.servings / float(max(r.servings, 1)), need);
        }
    }
    lines: list[ShoppingLine] = [];
    for (id, qty) in need.items() {
        i = find_ingredient(id);
        if i is not None {
            lines.append(
                ShoppingLine(
                    id=id,
                    name=i.name,
                    unit=i.unit,
                    qty=qty,
                    cost=qty * i.price,
                    allergens=[a for a in ALLERGENS if a in i.allergens],
                ),
            );
        }
    }
    lines = sorted(lines, key=lambda (x: ShoppingLine) -> str { x.name.lower() });
    return ShoppingList(lines=lines, total=sum([x.cost for x in lines]), meals=meals);
}
