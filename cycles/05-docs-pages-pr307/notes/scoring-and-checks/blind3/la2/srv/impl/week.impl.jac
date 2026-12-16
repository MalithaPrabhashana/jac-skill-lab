impl my_week -> Week {
    found = [root --> [?:Week]];
    if found {
        return found[0];
    }
    return root ++> Week();
}

impl planned -> list[Slot] {
    kept: list[Slot] = [];
    for s in [my_week() ->:Holds:->] {
        if [s ->:Cooks:->] {
            kept.append(s);
        } else {
            del s;
        }
    }
    return kept;
}

impl week_plan -> list[SlotView] {
    shown: list[SlotView] = [];
    for s in planned() {
        r = [s ->:Cooks:->][0];
        shown.append(
            SlotView(
                id=jid(s),
                day=s.day,
                recipe_id=jid(r),
                recipe_name=r.name,
                servings=s.servings,
                cost=cost_of(r, s.servings),
            ),
        );
    }
    return sorted(shown, key=lambda (v: SlotView) -> str { f"{v.day}{v.recipe_name.lower()}" });
}

impl plan_meal(day: int, recipe_id: str, servings: float) -> Outcome {
    if day < 0 or day > 6 {
        return Outcome(ok=False, error="Pick a day of the week.");
    }
    if servings <= 0 {
        return Outcome(ok=False, error="Servings must be more than 0.");
    }
    r = own_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="Pick one of your recipes.");
    }
    s = my_week() +>:Holds:+> Slot(day=day, servings=float(servings));
    s +>:Cooks:+> r;
    return Outcome(ok=True, id=jid(s));
}

impl unplan(slot_id: str) -> Outcome {
    for s in [my_week() ->:Holds:->] {
        if jid(s) == slot_id {
            del s;
            return Outcome(ok=True, id=slot_id);
        }
    }
    return Outcome(ok=False, error="That meal isn't in your plan.");
}

impl clear_week -> Outcome {
    for s in [my_week() ->:Holds:->] {
        del s;
    }
    return Outcome(ok=True);
}

impl shopping_list -> ShoppingList {
    total: dict[str, Need] = {};
    used_by: dict[str, list[str]] = {};
    meals = planned();
    for s in meals {
        r = [s ->:Cooks:->][0];
        mine: dict[str, Need] = {};
        needs(r, s.servings, mine);
        for (key, n) in mine.items() {
            if key in total {
                total[key].qty += n.qty;
            } else {
                total[key] = Need(ingredient=n.ingredient, qty=n.qty);
            }
            names = used_by.get(key, []);
            if r.name not in names {
                used_by[key] = names + [r.name];
            }
        }
    }
    lines = [
        ShopLine(
            ingredient_id=key,
            name=n.ingredient.name,
            unit=n.ingredient.unit,
            quantity=n.qty,
            cost=n.qty * n.ingredient.price,
            recipes=used_by[key],
        )
        for (key, n) in total.items()
    ];
    lines = sorted(lines, key=lambda (l: ShopLine) -> str { l.name.lower() });
    return ShoppingList(lines=lines, total=sum([l.cost for l in lines]), meals=len(meals));
}
