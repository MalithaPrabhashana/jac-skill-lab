impl my_meal(id: str) -> Meal | None {
    for m in [root --> [?:Meal]] {
        if jid(m) == id {
            return m;
        }
    }
    return None;
}

impl cooked(m: Meal) -> Recipe {
    return [m ->:Cooks:->][0];
}

impl plan -> list[MealView] {
    meals: list[MealView] = [];
    for m in [root --> [?:Meal]] {
        r = cooked(m);
        meals.append(
            MealView(
                id=jid(m),
                day=m.day,
                recipe_id=jid(r),
                recipe_name=r.name,
                servings=m.servings,
                cost=m.servings * serving_cost(r),
            ),
        );
    }
    return sorted(meals, key=lambda (v: MealView) -> int { DAYS.index(v.day) });
}

impl add_meal(day: str, recipe_id: str, servings: float) -> Outcome {
    if day not in DAYS {
        return Outcome(ok=False, error="Pick a day of the week.");
    }
    if servings <= 0 {
        return Outcome(ok=False, error="Plan at least some servings.");
    }
    r = my_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="Pick one of your recipes.");
    }
    m = root ++> Meal(day=day, servings=servings);
    m +>:Cooks:+> r;
    return Outcome(ok=True, id=jid(m));
}

impl change_meal(id: str, servings: float) -> Outcome {
    m = my_meal(id);
    if m is None {
        return Outcome(ok=False, error="That meal is not on your plan any more.");
    }
    if servings <= 0 {
        return Outcome(ok=False, error="Plan at least some servings.");
    }
    m.servings = servings;
    return Outcome(ok=True, id=id);
}

impl remove_meal(id: str) -> Outcome {
    m = my_meal(id);
    if m is None {
        return Outcome(ok=False, error="That meal is not on your plan any more.");
    }
    remove(m);
    return Outcome(ok=True, id=id);
}

impl clear_week -> Outcome {
    for m in [root --> [?:Meal]] {
        remove(m);
    }
    basket().got = [];
    return Outcome(ok=True);
}

impl ingredient_names(r: Recipe, into: dict[str, list[str]], dish: str) {
    for i in [r ->:UsesIngredient:->] {
        users = into.get(jid(i), []);
        if dish not in users {
            into[jid(i)] = users + [dish];
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        ingredient_names(sub, into, dish);
    }
}

impl shopping_list -> ShoppingList {
    totals: dict[str, float] = {};
    dishes: dict[str, list[str]] = {};
    meals = [root --> [?:Meal]];
    for m in meals {
        r = cooked(m);
        add_ingredients(r, m.servings / max(r.servings, 1), totals);
        ingredient_names(r, dishes, r.name);
    }
    larder = {jid(i): i for i in [root --> [?:Ingredient]]};
    have = basket().got;
    items: list[ShoppingItem] = [];
    total = 0.0;
    for (id, amount) in totals.items() {
        if id not in larder {
            continue;
        }
        i = larder[id];
        cost = amount * i.price;
        total += cost;
        items.append(
            ShoppingItem(
                id=id,
                name=i.name,
                unit=i.unit,
                quantity=amount,
                cost=cost,
                recipes=dishes.get(id, []),
                got=id in have,
            ),
        );
    }
    items = sorted(items, key=lambda (s: ShoppingItem) -> str { s.name.lower() });
    return ShoppingList(items=items, total=total, meals=len(meals));
}

impl basket -> Basket {
    found = [root --> [?:Basket]];
    if len(found) > 0 {
        return found[0];
    }
    return root ++> Basket();
}

impl mark_got(id: str, got: bool) -> Outcome {
    b = basket();
    rest = [x for x in b.got if x != id];
    b.got = rest + [id] if got else rest;
    return Outcome(ok=True, id=id);
}
