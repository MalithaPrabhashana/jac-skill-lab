impl clean_name(name: str) -> str {
    return " ".join(name.split());
}

impl check_ingredient(name: str, unit: str, price: float, allergens: list[str]) {
    if clean_name(name) == "" {
        raise RemoteRejected(detail="An ingredient needs a name.");
    }
    if unit not in UNITS {
        raise RemoteRejected(detail=f"The unit must be one of {', '.join(UNITS)}.");
    }
    if price < 0 {
        raise RemoteRejected(detail="The price can't be negative.");
    }
    for a in allergens {
        if a not in ALLERGENS {
            raise RemoteRejected(detail=f"'{a}' is not an allergen Larder knows.");
        }
    }
}

impl find_ingredient(id: str) -> Ingredient {
    for ing in [root --> [?:Ingredient]] {
        if jid(ing) == id {
            return ing;
        }
    }
    raise RemoteRejected(detail="That ingredient isn't in your larder.");
}

impl ingredient_named(name: str) -> Ingredient | None {
    wanted = clean_name(name).lower();
    for ing in [root --> [?:Ingredient]] {
        if ing.name.lower() == wanted {
            return ing;
        }
    }
    return None;
}

impl ingredient_info(ing: Ingredient) -> IngredientInfo {
    return IngredientInfo(
        id=jid(ing),
        name=ing.name,
        unit=ing.unit,
        price=ing.price,
        allergens=[a for a in ALLERGENS if a in ing.allergens],
        used_in=len([ing <-:UsesIngredient:<-]),
    );
}

impl list_ingredients -> list[IngredientInfo] {
    found = [ingredient_info(i) for i in [root --> [?:Ingredient]]];
    return sorted(found, key=lambda (i: IngredientInfo) -> str { i.name.lower() });
}

impl save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo {
    check_ingredient(name, unit, price, allergens);
    same = ingredient_named(name);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"Your larder already has '{same.name}'.");
    }
    kept = [a for a in ALLERGENS if a in allergens];
    if id == "" {
        made = root ++> Ingredient(name=clean_name(name), unit=unit, price=price, allergens=kept);
        return ingredient_info(made);
    }
    ing = find_ingredient(id);
    ing.name = clean_name(name);
    ing.unit = unit;
    ing.price = price;
    ing.allergens = kept;
    return ingredient_info(ing);
}

impl delete_ingredient(id: str) -> bool {
    ing = find_ingredient(id);
    del ing;
    return True;
}

impl FindUsers.climb with Recipe entry {
    key = jid(here);
    if key not in self.depth {
        self.depth[key] = 0;
        self.via[key] = [here.name];
    }
    for parent in [here <-:UsesRecipe:<-] {
        up = jid(parent);
        if up not in self.depth {
            self.depth[up] = self.depth[key] + 1;
            self.via[up] = [parent.name] + self.via[key];
            self.found.append(parent);
            visit parent;
        }
    }
}

impl find_recipe(id: str) -> Recipe {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe isn't in your larder.");
}

impl recipe_named(name: str) -> Recipe | None {
    wanted = clean_name(name).lower();
    for r in [root --> [?:Recipe]] {
        if r.name.lower() == wanted {
            return r;
        }
    }
    return None;
}

impl check_recipe(name: str, servings: int) {
    if clean_name(name) == "" {
        raise RemoteRejected(detail="A recipe needs a name.");
    }
    if servings < 1 {
        raise RemoteRejected(detail="A recipe makes at least 1 serving.");
    }
}

impl batch_cost(r: Recipe, memo: dict[str, float]) -> float {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    total = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        ing: Ingredient = [e -->][0];
        total += e.qty * ing.price;
    }
    for u in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [u -->][0];
        total += u.servings * serving_cost(sub, memo);
    }
    memo[key] = total;
    return total;
}

impl serving_cost(r: Recipe, memo: dict[str, float]) -> float {
    return batch_cost(r, memo) / max(r.servings, 1);
}

impl traces(r: Recipe) -> list[Trace] {
    found: list[Trace] = [];
    for ing in [r ->:UsesIngredient:->] {
        for a in ing.allergens {
            found.append(Trace(allergen=a, ingredient=ing.name, path=[]));
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        for t in traces(sub) {
            found.append(Trace(allergen=t.allergen, ingredient=t.ingredient, path=[sub] + t.path));
        }
    }
    return found;
}

impl allergens_of(r: Recipe) -> list[str] {
    present = {t.allergen for t in traces(r)};
    return [a for a in ALLERGENS if a in present];
}

impl path_between(start: Recipe, goal: Recipe) -> list[Recipe] {
    if jid(start) == jid(goal) {
        return [start];
    }
    for sub in [start ->:UsesRecipe:->] {
        rest = path_between(sub, goal);
        if len(rest) > 0 {
            return [start] + rest;
        }
    }
    return [];
}

impl users_of(r: Recipe) -> list[UsedIn] {
    w = r spawn FindUsers();
    lines = [
        UsedIn(id=jid(p), name=p.name, depth=w.depth[jid(p)], path=w.via[jid(p)])
        for p in w.found
    ];
    return sorted(lines, key=lambda (u: UsedIn) -> str { f"{u.depth:03d}{u.name.lower()}" });
}

impl summary(r: Recipe, memo: dict[str, float]) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r, memo),
        allergens=allergens_of(r),
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
    );
}

impl detail(r: Recipe) -> RecipeDetail {
    memo: dict[str, float] = {};
    uses: list[UseLine] = [];
    for e in [edge r ->:UsesIngredient:->] {
        ing: Ingredient = [e -->][0];
        uses.append(
            UseLine(
                kind="ingredient",
                id=jid(ing),
                name=ing.name,
                quantity=e.qty,
                unit=ing.unit,
                cost=e.qty * ing.price,
                allergens=[a for a in ALLERGENS if a in ing.allergens],
            ),
        );
    }
    for u in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [u -->][0];
        uses.append(
            UseLine(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                quantity=u.servings,
                unit="servings" if u.servings != 1.0 else "serving",
                cost=u.servings * serving_cost(sub, memo),
                allergens=allergens_of(sub),
            ),
        );
    }
    grouped: dict[str, list[AllergenSource]] = {};
    for t in traces(r) {
        src = AllergenSource(
            ingredient=t.ingredient,
            via=t.path[0].name if len(t.path) > 0 else "",
            via_id=jid(t.path[0]) if len(t.path) > 0 else "",
            path=[p.name for p in t.path],
        );
        grouped[t.allergen] = grouped.get(t.allergen, []) + [src];
    }
    total = batch_cost(r, memo);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=[AllergenInfo(allergen=a, sources=grouped[a]) for a in ALLERGENS if a in grouped],
        used_in=users_of(r),
    );
}

impl use_ingredient(r: Recipe, ing: Ingredient, qty: float) {
    for e in [edge r ->:UsesIngredient:-> ing] {
        e.qty = qty;
        return;
    }
    r +>:UsesIngredient(qty=qty):+> ing;
}

impl use_recipe(r: Recipe, sub: Recipe, servings: float) {
    loop = path_between(sub, r);
    if len(loop) > 0 {
        names = [r.name] + [p.name for p in loop];
        if jid(sub) == jid(r) {
            raise RemoteRejected(detail=f"{r.name} can't use itself.");
        }
        raise RemoteRejected(
            detail=f"{r.name} can't use {sub.name}: {sub.name} already uses {r.name}, "
                + "so these recipes would form a loop: "
                + " → ".join(names)
                + ".",
        );
    }
    for e in [edge r ->:UsesRecipe:-> sub] {
        e.servings = servings;
        return;
    }
    r +>:UsesRecipe(servings=servings):+> sub;
}

impl list_recipes -> list[RecipeSummary] {
    memo: dict[str, float] = {};
    found = [summary(r, memo) for r in [root --> [?:Recipe]]];
    return sorted(found, key=lambda (s: RecipeSummary) -> str { s.name.lower() });
}

impl get_recipe(id: str) -> RecipeDetail {
    return detail(find_recipe(id));
}

impl save_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    check_recipe(name, servings);
    same = recipe_named(name);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"You already have a recipe called '{same.name}'.");
    }
    kept = [s.strip() for s in steps if s.strip() != ""];
    if id == "" {
        made = root ++> Recipe(name=clean_name(name), servings=servings, steps=kept);
        return detail(made);
    }
    r = find_recipe(id);
    r.name = clean_name(name);
    r.servings = servings;
    r.steps = kept;
    return detail(r);
}

impl delete_recipe(id: str) -> bool {
    r = find_recipe(id);
    del r;
    return True;
}

impl add_use(recipe_id: str, kind: str, target_id: str, quantity: float) -> RecipeDetail {
    r = find_recipe(recipe_id);
    if quantity <= 0 {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    if kind == "ingredient" {
        use_ingredient(r, find_ingredient(target_id), quantity);
    } elif kind == "recipe" {
        use_recipe(r, find_recipe(target_id), quantity);
    } else {
        raise RemoteRejected(detail="A recipe uses an ingredient or another recipe.");
    }
    return detail(r);
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail {
    r = find_recipe(recipe_id);
    if kind == "ingredient" {
        ing = find_ingredient(target_id);
        r del ->:UsesIngredient:-> ing;
    } else {
        sub = find_recipe(target_id);
        r del ->:UsesRecipe:-> sub;
    }
    return detail(r);
}
