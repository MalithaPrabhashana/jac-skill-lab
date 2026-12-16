impl my_meals -> list[Meal] {
    kept: list[Meal] = [];
    for m in [root --> [?:Meal]] {
        if meal_recipe(m) is None {
            del m;
        } else {
            kept.append(m);
        }
    }
    return kept;
}

impl find_meal(id: str) -> Meal {
    for m in [root --> [?:Meal]] {
        if jid(m) == id {
            return m;
        }
    }
    raise RemoteRejected(detail="That meal is not on your plan.");
}

impl meal_recipe(m: Meal) -> Recipe | None {
    found = [m ->:Cooks:->];
    if len(found) == 0 {
        return None;
    }
    return found[0];
}

impl check_meal(day: int, servings: int) {
    if day < 0 or day >= DAYS {
        refuse("Pick a day of the week.");
    }
    if servings < 1 {
        refuse("A meal is at least one serving.");
    }
}

impl get_plan -> list[MealView] {
    costs: dict[str, float] = {};
    held: dict[str, dict[str, list[str]]] = {};
    out: list[MealView] = [];
    for m in my_meals() {
        r = meal_recipe(m);
        if r is not None {
            out.append(
                MealView(
                    id=jid(m),
                    day=m.day,
                    servings=m.servings,
                    recipe_id=jid(r),
                    recipe_name=r.name,
                    cost=per_serving(r, costs) * m.servings,
                    allergens=ordered(list(allergen_paths(r, held).keys())),
                ),
            );
        }
    }
    out.sort(key=lambda (v: MealView) -> str { str(v.day) + v.recipe_name.lower() });
    return out;
}

impl add_meal(day: int, recipe_id: str, servings: int) -> list[MealView] {
    check_meal(day, servings);
    r = find_recipe(recipe_id);
    m = root ++> Meal(day=day, servings=servings);
    m +>:Cooks:+> r;
    return get_plan();
}

impl update_meal(id: str, servings: int) -> list[MealView] {
    m = find_meal(id);
    check_meal(m.day, servings);
    m.servings = servings;
    return get_plan();
}

impl remove_meal(id: str) -> list[MealView] {
    m = find_meal(id);
    del m;
    return get_plan();
}

impl clear_plan -> list[MealView] {
    for m in [root --> [?:Meal]] {
        del m;
    }
    my_basket().got = [];
    return [];
}

impl shopping_list -> ShoppingList {
    needed: dict[str, float] = {};
    meals = my_meals();
    for m in meals {
        r = meal_recipe(m);
        if r is not None {
            expand(r, float(m.servings), needed);
        }
    }
    lines: list[ShoppingLine] = [];
    total = 0.0;
    ticked = my_basket().got;
    for i in my_ingredients() {
        key = jid(i);
        if key in needed and needed[key] > 0 {
            cost = needed[key] * i.price;
            bought: bool = key in ticked;
            total += cost;
            lines.append(
                ShoppingLine(
                    id=key, name=i.name, unit=i.unit, qty=needed[key], cost=cost, got=bought
                ),
            );
        }
    }
    return ShoppingList(lines=lines, total=total, meals=len(meals));
}

impl my_basket -> Basket {
    found = [root --> [?:Basket]];
    if len(found) > 0 {
        return found[0];
    }
    return root ++> Basket();
}

impl mark_got(ingredient_id: str, got: bool) -> ShoppingList {
    b = my_basket();
    rest = [x for x in b.got if x != ingredient_id];
    if got {
        rest.append(ingredient_id);
    }
    b.got = rest;
    return shopping_list();
}
