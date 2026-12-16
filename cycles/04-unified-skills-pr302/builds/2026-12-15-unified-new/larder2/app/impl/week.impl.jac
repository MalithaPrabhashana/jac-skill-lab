impl get_plan -> list[PlanItem] {
    items: list[PlanItem] = [];
    for p in my_plan() {
        dish = planned_recipe(p);
        if dish is None {
            continue;
        }
        items.append(
            PlanItem(
                id=jid(p),
                day=p.day,
                recipe_id=jid(dish),
                recipe_name=dish.name,
                servings=p.servings,
                cost=serving_cost(dish) * p.servings,
            ),
        );
    }
    return items;
}

impl plan_meal(day: str, recipe_id: str, servings: float) -> Outcome {
    if day not in DAYS {
        return refused("Pick a day of the week.");
    }
    dish = find_recipe(recipe_id);
    if dish is None {
        return refused("Pick one of your recipes.");
    }
    if servings <= 0.0 or servings > 1000.0 {
        return refused("Servings must be more than 0.");
    }
    slot = root ++> PlanEntry(day=day, servings=servings);
    slot +>:Cooks:+> dish;
    return done(jid(slot), f"{dish.name} on {day}, {amount(servings)} servings.");
}

impl change_meal(id: str, servings: float) -> Outcome {
    slot = find_entry(id);
    if slot is None {
        return refused("That meal is not on your plan.");
    }
    if servings <= 0.0 or servings > 1000.0 {
        return refused("Servings must be more than 0.");
    }
    slot.servings = servings;
    return done(id, "Servings changed.");
}

impl remove_meal(id: str) -> Outcome {
    slot = find_entry(id);
    if slot is None {
        return refused("That meal is not on your plan.");
    }
    del slot;
    return done("", "Removed from the plan.");
}

impl clear_week -> Outcome {
    gone = 0;
    for p in [root --> [?:PlanEntry]] {
        del p;
        gone += 1;
    }
    return done("", "Cleared the week." if gone > 0 else "The week was already empty.");
}

impl shopping_list -> ShoppingList {
    return shop_for(my_plan());
}
