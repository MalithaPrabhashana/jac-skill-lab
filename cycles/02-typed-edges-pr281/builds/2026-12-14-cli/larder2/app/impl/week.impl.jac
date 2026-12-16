impl day_node(at: int) -> Day {
    found = [root --> [?:Day, index == at]];
    if found {
        return found[0];
    }
    return root ++> Day(index=at);
}

impl basket -> Basket {
    found = [root --> [?:Basket]];
    if found {
        return found[0];
    }
    return root ++> Basket();
}

impl find_planned(entry_id: str) -> Planned | None {
    for d in [root --> [?:Day]] {
        for e in [edge d ->:Planned:->] {
            if jid(e) == entry_id {
                return e;
            }
        }
    }
    return None;
}

impl expand(
    r: Recipe,
    servings: float,
    totals: dict[str, float],
    found: dict[str, Ingredient],
    dishes: dict[str, list[str]],
    dish: str,
) {
    factor = servings / max(r.servings, 1);
    for e in [edge r ->:UsesIngredient:->] {
        ing = [e -->][0];
        k = jid(ing);
        totals[k] = totals.get(k, 0.0) + e.qty * factor;
        found[k] = ing;
        have = dishes.get(k, []);
        if dish not in have {
            dishes[k] = have + [dish];
        }
    }
    for se in [edge r ->:UsesRecipe:->] {
        expand([se -->][0], se.qty * factor, totals, found, dishes, dish);
    }
}

impl week_plan -> Week {
    costs: dict[str, float] = {};
    days: list[PlanDay] = [];
    total = 0.0;
    for (n, called) in enumerate(DAYS) {
        entries: list[PlanEntry] = [];
        day_cost = 0.0;
        for d in [root --> [?:Day, index == n]] {
            for e in [edge d ->:Planned:->] {
                r = [e -->][0];
                cost = e.servings * serving_cost(r, costs);
                day_cost += cost;
                entries.append(
                    PlanEntry(
                        id=jid(e), recipe_id=jid(r), name=r.name, servings=e.servings, cost=cost
                    ),
                );
            }
        }
        total += day_cost;
        days.append(PlanDay(index=n, name=called, entries=entries, cost=day_cost));
    }
    return Week(days=days, total=total);
}

impl plan_recipe(day: int, recipe_id: str, servings: float) -> Outcome {
    if day < 0 or day >= len(DAYS) {
        return Outcome(ok=False, message="Pick a day of the week.");
    }
    if servings <= 0 {
        return Outcome(ok=False, message="Plan at least some servings.");
    }
    r = own_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, message="Pick one of your recipes.");
    }
    d = day_node(day);
    for e in [edge d ->:Planned:->] {
        if [e -->][0] == r {
            e.servings = e.servings + servings;
            return Outcome(
                ok=True,
                message=f"{r.name} on {DAYS[day]} is now {e.servings:g} servings.",
                id=jid(e),
            );
        }
    }
    d +>:Planned(servings=servings):+> r;
    return Outcome(ok=True, message=f"Put {servings:g} servings of {r.name} on {DAYS[day]}.");
}

impl set_planned(entry_id: str, servings: float) -> Outcome {
    if servings <= 0 {
        return Outcome(ok=False, message="Plan at least some servings.");
    }
    e = find_planned(entry_id);
    if e is None {
        return Outcome(ok=False, message="That isn't in your plan.");
    }
    e.servings = servings;
    return Outcome(ok=True, message="Servings saved.");
}

impl unplan(entry_id: str) -> Outcome {
    for d in [root --> [?:Day]] {
        for e in [edge d ->:Planned:->] {
            if jid(e) == entry_id {
                gone = [e -->][0].name;
                del e;
                return Outcome(ok=True, message=f"Took {gone} off {DAYS[d.index]}.");
            }
        }
    }
    return Outcome(ok=False, message="That isn't in your plan.");
}

impl clear_week -> Outcome {
    for d in [root --> [?:Day]] {
        for e in [edge d ->:Planned:->] {
            del e;
        }
    }
    basket().got = [];
    return Outcome(ok=True, message="The week is clear.");
}

impl shopping_list -> ShoppingList {
    totals: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    dishes: dict[str, list[str]] = {};
    meals = 0;
    for d in [root --> [?:Day]] {
        for e in [edge d ->:Planned:->] {
            r = [e -->][0];
            meals += 1;
            expand(r, e.servings, totals, found, dishes, r.name);
        }
    }
    got = basket().got;
    lines: list[ShopLine] = [];
    total = 0.0;
    for (k, qty) in totals.items() {
        ing = found[k];
        cost = qty * ing.price;
        total += cost;
        lines.append(
            ShopLine(
                id=k,
                name=ing.name,
                unit=ing.unit,
                qty=qty,
                price=ing.price,
                cost=cost,
                dishes=dishes.get(k, []),
                got=k in got,
            ),
        );
    }
    return ShoppingList(
        lines=sorted(lines, key=lambda (l: ShopLine) -> str { l.name.lower() }),
        total=total,
        meals=meals,
    );
}

impl tick(ingredient_id: str, got: bool) -> Outcome {
    b = basket();
    if got and ingredient_id not in b.got {
        b.got = b.got + [ingredient_id];
    } elif not got {
        b.got = [k for k in b.got if k != ingredient_id];
    }
    return Outcome(ok=True);
}
