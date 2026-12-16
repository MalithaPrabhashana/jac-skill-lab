impl week_plan -> list[PlanEntry] {
    return plan_entries(my_week());
}

impl plan_recipe(day: str, recipe_id: str, servings: float) -> Saved {
    if day not in DAYS {
        return Saved(ok=False, message="Pick a day of the week.");
    }
    r = find_recipe(recipe_id);
    if r is None {
        return Saved(ok=False, message="Pick one of your recipes.");
    }
    if servings <= 0.0 {
        return Saved(ok=False, message="Plan at least some servings.");
    }
    week = my_week();
    week +>:Planned(day=day, servings=float(servings)):+> r;
    return Saved(ok=True, message=f"{r.name} on {day}, {amount_text(servings)} servings.");
}

impl unplan(entry_id: str) -> Saved {
    for p in [edge my_week() ->:Planned:->] {
        if jid(p) == entry_id {
            name = [p -->][0].name;
            day = p.day;
            del p;
            return Saved(ok=True, message=f"Took {name} off {day}.");
        }
    }
    return Saved(ok=False, message="That meal is not on your plan.");
}

impl clear_week -> Saved {
    week = my_week();
    for p in [edge week ->:Planned:->] {
        del p;
    }
    return Saved(ok=True, message="The week is clear.");
}

impl shopping_list -> ShoppingList {
    return shopping_for(my_week());
}
