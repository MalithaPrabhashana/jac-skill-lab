impl find_plan_item(id: str) -> PlanItem | None {
    for p in [root --> [?:PlanItem]] {
        if jid(p) == id {
            return p;
        }
    }
    return None;
}

impl plan_recipe(p: PlanItem) -> Recipe | None {
    found = [p ->:Plans:->];
    return found[0] if len(found) > 0 else None;
}

impl list_plan -> list[PlanEntry] {
    out: list[PlanEntry] = [];
    for p in [root --> [?:PlanItem]] {
        r = plan_recipe(p);
        if r is not None {
            out.append(
                PlanEntry(
                    id=jid(p),
                    day=p.day,
                    recipe_id=jid(r),
                    recipe_name=r.name,
                    servings=p.servings,
                    cost=per_serving(r, cost_of(r)) * p.servings,
                ),
            );
        }
    }
    return sorted(out, key=lambda (e: PlanEntry) -> str { f"{e.day}-{e.recipe_name.lower()}" });
}

impl add_to_plan(day: int, recipe_id: str, servings: float) -> Outcome {
    if day < 0 or day > 6 {
        return Outcome(ok=False, error="Pick a day of the week.");
    }
    if servings <= 0 or servings > 1000 {
        return Outcome(ok=False, error="Servings must be more than 0.");
    }
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    p = root ++> PlanItem(day=day, servings=servings);
    p +>:Plans:+> r;
    return Outcome(ok=True, id=jid(p));
}

impl set_plan_servings(id: str, servings: float) -> Outcome {
    p = find_plan_item(id);
    if p is None {
        return Outcome(ok=False, error="That meal is not in your plan.");
    }
    if servings <= 0 or servings > 1000 {
        return Outcome(ok=False, error="Servings must be more than 0.");
    }
    p.servings = servings;
    return Outcome(ok=True, id=id);
}

impl remove_from_plan(id: str) -> Outcome {
    p = find_plan_item(id);
    if p is None {
        return Outcome(ok=False, error="That meal is not in your plan.");
    }
    remove(p);
    return Outcome(ok=True, id=id);
}

impl clear_plan -> Outcome {
    for p in [root --> [?:PlanItem]] {
        remove(p);
    }
    return Outcome(ok=True);
}

impl shopping_list -> ShoppingList {
    needs: dict[str, Need] = {};
    used_by: dict[str, list[str]] = {};
    meals = 0;
    for p in [root --> [?:PlanItem]] {
        r = plan_recipe(p);
        if r is None {
            continue;
        }
        meals += 1;
        mine: dict[str, Need] = {};
        needs_of(r, p.servings, mine, set());
        for (k, n) in mine.items() {
            if k in needs {
                needs[k].qty += n.qty;
            } else {
                needs[k] = Need(ingredient=n.ingredient, qty=n.qty);
                used_by[k] = [];
            }
            if r.name not in used_by[k] {
                used_by[k].append(r.name);
            }
        }
    }
    items: list[ShoppingItem] = [];
    total = 0.0;
    for (k, n) in needs.items() {
        i = n.ingredient;
        cost = i.price * n.qty;
        total += cost;
        items.append(
            ShoppingItem(
                id=k,
                name=i.name,
                unit=i.unit,
                qty=n.qty,
                price=i.price,
                cost=cost,
                recipes=sorted(used_by[k]),
            ),
        );
    }
    items = sorted(items, key=lambda (s: ShoppingItem) -> str { s.name.lower() });
    return ShoppingList(items=items, total=total, meals=meals);
}
