impl ingredient_info(i: Ingredient) -> IngredientInfo {
    return IngredientInfo(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=ordered_allergens(i.allergens),
        used_in=sorted([r.name for r in [i <-:UsesIngredient:<-]]),
    );
}

impl list_ingredients -> list[IngredientInfo] {
    return [ingredient_info(i) for i in ingredients()];
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientInfo {
    n = check_ingredient(name, unit, price, allergens, "");
    i = root ++> Ingredient(name=n, unit=unit, price=price, allergens=ordered_allergens(allergens));
    return ingredient_info(i);
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo {
    i = find_ingredient(id);
    n = check_ingredient(name, unit, price, allergens, id);
    i.name = n;
    i.unit = unit;
    i.price = price;
    i.allergens = ordered_allergens(allergens);
    return ingredient_info(i);
}

impl delete_ingredient(id: str) -> str {
    i = find_ingredient(id);
    users = sorted([r.name for r in [i <-:UsesIngredient:<-]]);
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{i.name} is used in {', '.join(users)}. Take it out of those recipes first."
        );
    }
    name = i.name;
    del i;
    return name;
}

impl recipe_card(r: Recipe) -> RecipeCard {
    return RecipeCard(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r),
        allergens=allergens_of(r),
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
        used_in=len(users_of(r).found),
    );
}

impl recipe_detail(r: Recipe) -> RecipeDetail {
    uses: list[UseLine] = [];
    for i in sorted(
        [r ->:UsesIngredient:->], key=lambda (x: Ingredient) -> str { x.name.lower() }
    ) {
        q = ingredient_qty(r, i);
        uses.append(
            UseLine(
                kind="ingredient",
                id=jid(i),
                name=i.name,
                qty=q,
                unit=i.unit,
                cost=q * i.price,
                allergens=ordered_allergens(i.allergens),
            ),
        );
    }
    for s in sorted([r ->:UsesRecipe:->], key=lambda (x: Recipe) -> str { x.name.lower() }) {
        q = recipe_qty(r, s);
        uses.append(
            UseLine(
                kind="recipe",
                id=jid(s),
                name=s.name,
                qty=q,
                unit="servings",
                cost=q * serving_cost(s),
                allergens=allergens_of(s),
            ),
        );
    }
    into: dict[str, list[list[str]]] = {};
    allergen_paths(r, [], set(), into);
    sources: list[AllergenSource] = [];
    for a in ordered_allergens(list(into.keys())) {
        paths = into[a];
        firsts: list[str] = [];
        for p in paths {
            if p[0] not in firsts {
                firsts.append(p[0]);
            }
        }
        sources.append(AllergenSource(allergen=a, brought_by=firsts, paths=paths));
    }
    walk = users_of(r);
    used: list[UsedInLine] = [];
    for u in walk.found {
        via = walk.via[jid(u)];
        used.append(UsedInLine(id=jid(u), name=u.name, direct=via == r.name, via=via));
    }
    total = total_cost(r, set());
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        total_cost=total,
        cost_per_serving=total / float(max(r.servings, 1)),
        allergens=sources,
        used_in=used,
    );
}

impl list_recipes -> list[RecipeCard] {
    return [recipe_card(r) for r in recipes()];
}

impl get_recipe(id: str) -> RecipeDetail {
    return recipe_detail(find_recipe(id));
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> RecipeDetail {
    n = check_recipe(name, servings, "");
    r = root ++> Recipe(name=n, servings=servings, steps=clean_steps(steps));
    return recipe_detail(r);
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = find_recipe(id);
    n = check_recipe(name, servings, id);
    r.name = n;
    r.servings = servings;
    r.steps = clean_steps(steps);
    return recipe_detail(r);
}

impl delete_recipe(id: str) -> str {
    r = find_recipe(id);
    users = sorted([u.name for u in [r <-:UsesRecipe:<-]]);
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{r.name} is used in {', '.join(users)}. Take it out of those recipes first."
        );
    }
    name = r.name;
    del r;
    return name;
}

impl add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail {
    r = find_recipe(recipe_id);
    q = check_qty(qty);
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        if len([edge r ->:UsesIngredient:-> i]) > 0 {
            for e in [edge r ->:UsesIngredient:-> i] {
                e.qty = q;
            }
        } else {
            r +>:UsesIngredient(qty=q):+> i;
        }
    } elif kind == "recipe" {
        s = find_recipe(target_id);
        loop = loop_if_used(r, s);
        if len(loop) > 0 {
            if jid(s) == jid(r) {
                raise RemoteRejected(detail=f"{r.name} can't use itself.");
            }
            raise RemoteRejected(
                detail=f"{r.name} can't use {s.name}: {s.name} already uses {r.name}, so {r.name} "
                    f"would contain itself. The loop: {' → '.join(loop)}.",
            );
        }
        if len([edge r ->:UsesRecipe:-> s]) > 0 {
            for link in [edge r ->:UsesRecipe:-> s] {
                link.qty = q;
            }
        } else {
            r +>:UsesRecipe(qty=q):+> s;
        }
    } else {
        raise RemoteRejected(detail="A recipe uses an ingredient or another recipe.");
    }
    return recipe_detail(r);
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail {
    r = find_recipe(recipe_id);
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        r del ->:UsesIngredient:-> i;
    } else {
        s = find_recipe(target_id);
        r del ->:UsesRecipe:-> s;
    }
    return recipe_detail(r);
}

impl plan_entries -> list[PlanEntry] {
    out: list[PlanEntry] = [];
    for d in week() {
        for r in [d ->:Planned:->] {
            for e in [edge d ->:Planned:-> r] {
                out.append(
                    PlanEntry(
                        id=jid(e),
                        day=d.index,
                        recipe_id=jid(r),
                        recipe_name=r.name,
                        servings=e.servings,
                        cost=serving_cost(r) * e.servings,
                    ),
                );
            }
        }
    }
    return out;
}

impl check_servings(servings: float) -> float {
    if servings <= 0.0 or servings > 1000.0 {
        raise RemoteRejected(detail="Servings is a number above zero.");
    }
    return servings;
}

impl find_planned(id: str) -> Planned {
    for d in week() {
        for e in [edge d ->:Planned:->] {
            if jid(e) == id {
                return e;
            }
        }
    }
    raise RemoteRejected(detail="That meal is no longer on your plan.");
}

impl get_plan -> list[PlanEntry] {
    return plan_entries();
}

impl plan_recipe(day: int, recipe_id: str, servings: float) -> list[PlanEntry] {
    if day < 0 or day > 6 {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    s = check_servings(servings);
    r = find_recipe(recipe_id);
    d = week()[day];
    d +>:Planned(servings=s):+> r;
    return plan_entries();
}

impl set_planned_servings(id: str, servings: float) -> list[PlanEntry] {
    e = find_planned(id);
    e.servings = check_servings(servings);
    return plan_entries();
}

impl unplan(id: str) -> list[PlanEntry] {
    e = find_planned(id);
    del e;
    return plan_entries();
}

impl clear_plan -> list[PlanEntry] {
    for d in week() {
        for r in [d ->:Planned:->] {
            d del ->:Planned:-> r;
        }
    }
    return plan_entries();
}

impl shopping_list -> ShoppingList {
    need: dict[str, float] = {};
    dishes: dict[str, list[str]] = {};
    meals = 0;
    for d in week() {
        for r in [d ->:Planned:->] {
            for e in [edge d ->:Planned:-> r] {
                meals += 1;
                one: dict[str, float] = {};
                expand(r, e.servings, set(), one);
                for (k, q) in one.items() {
                    need[k] = need.get(k, 0.0) + q;
                    seen = dishes.get(k, []);
                    if r.name not in seen {
                        dishes[k] = seen + [r.name];
                    }
                }
            }
        }
    }
    lines: list[ShoppingLine] = [];
    total = 0.0;
    for i in ingredients() {
        k = jid(i);
        if k in need and need[k] > 0.0 {
            cost = need[k] * i.price;
            total += cost;
            lines.append(
                ShoppingLine(
                    id=k,
                    name=i.name,
                    unit=i.unit,
                    qty=need[k],
                    price=i.price,
                    cost=cost,
                    dishes=dishes.get(k, []),
                ),
            );
        }
    }
    return ShoppingList(lines=lines, total=total, meals=meals);
}
