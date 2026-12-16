impl clean_allergens(given: list[str]) -> list[str] {
    picked: list[str] = [];
    for a in ALLERGENS {
        if a in [g.strip().lower() for g in given] {
            picked.append(a);
        }
    }
    return picked;
}

impl check_ingredient(name: str, unit: str, price: float, except_id: str) -> str {
    if name.strip() == "" {
        return "An ingredient needs a name.";
    }
    if unit not in UNITS {
        return f"The unit must be one of {', '.join(UNITS)}.";
    }
    if price < 0 {
        return "The price can't be negative.";
    }
    for other in [root --> [?:Ingredient]] {
        if jid(other) != except_id and other.name.lower() == name.strip().lower() {
            return f"You already have an ingredient called {other.name}.";
        }
    }
    return "";
}

impl find_ingredient(id: str) -> Ingredient | None {
    for ing in [root --> [?:Ingredient]] {
        if jid(ing) == id {
            return ing;
        }
    }
    return None;
}

impl ingredient_view(ing: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(ing),
        name=ing.name,
        unit=ing.unit,
        price=ing.price,
        allergens=ing.allergens,
        used_in=sorted([r.name for r in [ing <-:UsesIngredient:<-]]),
    );
}

impl list_ingredients -> list[IngredientView] {
    found = [ingredient_view(i) for i in [root --> [?:Ingredient]]];
    return sorted(found, key=lambda (v: IngredientView) -> str { v.name.lower() });
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    problem = check_ingredient(name, unit, price, "");
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    ing = root ++> Ingredient(
        name=name.strip(), unit=unit, price=price, allergens=clean_allergens(allergens)
    );
    return Outcome(ok=True, id=jid(ing));
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome {
    ing = find_ingredient(id);
    if ing is None {
        return Outcome(ok=False, error="That ingredient isn't in your larder.");
    }
    problem = check_ingredient(name, unit, price, id);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    ing.name = name.strip();
    ing.unit = unit;
    ing.price = price;
    ing.allergens = clean_allergens(allergens);
    return Outcome(ok=True, id=id);
}

impl delete_ingredient(id: str) -> Outcome {
    ing = find_ingredient(id);
    if ing is None {
        return Outcome(ok=False, error="That ingredient isn't in your larder.");
    }
    users = sorted([r.name for r in [ing <-:UsesIngredient:<-]]);
    if users {
        return Outcome(
            ok=False, error=f"{ing.name} is used in {', '.join(users)}. Remove it there first."
        );
    }
    del ing;
    return Outcome(ok=True, id=id);
}

impl FindUsers.climb with Recipe entry {
    here_trail = self.trail.get(jid(here), []);
    for parent in [here <-:UsesRecipe:<-] {
        pid = jid(parent);
        if pid == self.start or pid in self.seen {
            continue;
        }
        self.seen.add(pid);
        chain = [parent.name] + here_trail;
        self.trail[pid] = chain;
        self.found.append(
            UsedInView(
                id=pid, name=parent.name, direct=len(here_trail) == 0, path=" → ".join(chain)
            ),
        );
        visit parent;
    }
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl check_recipe(name: str, servings: int, except_id: str) -> str {
    if name.strip() == "" {
        return "A recipe needs a name.";
    }
    if servings < 1 {
        return "A recipe makes at least one serving.";
    }
    for other in [root --> [?:Recipe]] {
        if jid(other) != except_id and other.name.lower() == name.strip().lower() {
            return f"You already have a recipe called {other.name}.";
        }
    }
    return "";
}

impl find_recipe(id: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl batch_cost(r: Recipe, memo: dict[str, float]) -> float {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    memo[key] = 0.0;
    total = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        for ing in [e -->] {
            total += e.qty * ing.price;
        }
    }
    for u in [edge r ->:UsesRecipe:->] {
        for sub in [u -->] {
            total += u.qty * batch_cost(sub, memo) / max(sub.servings, 1);
        }
    }
    memo[key] = total;
    return total;
}

impl allergen_paths(r: Recipe, trail: list[str], out: dict[str, list[list[str]]]) {
    if len(trail) > 12 {
        return;
    }
    for ing in [r ->:UsesIngredient:->] {
        for a in ing.allergens {
            if a not in out {
                out[a] = [];
            }
            if len(out[a]) < 40 {
                out[a].append(trail + [ing.name]);
            }
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        allergen_paths(sub, trail + [sub.name], out);
    }
}

impl allergens_of(r: Recipe) -> list[str] {
    out: dict[str, list[list[str]]] = {};
    allergen_paths(r, [], out);
    return [a for a in ALLERGENS if a in out];
}

impl allergen_sources(r: Recipe) -> list[AllergenSource] {
    out: dict[str, list[list[str]]] = {};
    allergen_paths(r, [], out);
    sources: list[AllergenSource] = [];
    for a in ALLERGENS {
        if a not in out {
            continue;
        }
        direct: list[str] = [];
        via: list[str] = [];
        paths: list[str] = [];
        for p in out[a] {
            if len(p) == 1 {
                if p[0] not in direct {
                    direct.append(p[0]);
                }
            } else {
                if p[0] not in via {
                    via.append(p[0]);
                }
                line = " → ".join(p);
                if line not in paths {
                    paths.append(line);
                }
            }
        }
        sources.append(AllergenSource(allergen=a, direct=direct, via=via, paths=paths));
    }
    return sources;
}

impl path_down(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe] {
    if jid(start) == jid(goal) {
        return [start];
    }
    seen.add(jid(start));
    for sub in [start ->:UsesRecipe:->] {
        if jid(sub) in seen {
            continue;
        }
        rest = path_down(sub, goal, seen);
        if len(rest) > 0 {
            return [start] + rest;
        }
    }
    return [];
}

impl users_of(r: Recipe) -> list[UsedInView] {
    w = r spawn FindUsers(start=jid(r));
    return w.found;
}

impl use_views(r: Recipe, memo: dict[str, float]) -> list[UseView] {
    views: list[UseView] = [];
    for e in [edge r ->:UsesIngredient:->] {
        for ing in [e -->] {
            views.append(
                UseView(
                    id=jid(e),
                    kind="ingredient",
                    target_id=jid(ing),
                    name=ing.name,
                    quantity=e.qty,
                    unit=ing.unit,
                    cost=e.qty * ing.price,
                    allergens=ing.allergens,
                ),
            );
        }
    }
    for u in [edge r ->:UsesRecipe:->] {
        for sub in [u -->] {
            views.append(
                UseView(
                    id=jid(u),
                    kind="recipe",
                    target_id=jid(sub),
                    name=sub.name,
                    quantity=u.qty,
                    unit="serving" if u.qty == 1 else "servings",
                    cost=u.qty * batch_cost(sub, memo) / max(sub.servings, 1),
                    allergens=allergens_of(sub),
                ),
            );
        }
    }
    return views;
}

impl list_recipes -> list[RecipeSummary] {
    memo: dict[str, float] = {};
    found: list[RecipeSummary] = [];
    for r in [root --> [?:Recipe]] {
        found.append(
            RecipeSummary(
                id=jid(r),
                name=r.name,
                servings=r.servings,
                cost_per_serving=batch_cost(r, memo) / max(r.servings, 1),
                allergens=allergens_of(r),
                uses=len([edge r ->:UsesIngredient:->]) + len([edge r ->:UsesRecipe:->]),
                used_by=len([r <-:UsesRecipe:<-]),
            ),
        );
    }
    return sorted(found, key=lambda (v: RecipeSummary) -> str { v.name.lower() });
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> Outcome {
    problem = check_recipe(name, servings, "");
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    r = root ++> Recipe(name=name.strip(), servings=servings, steps=clean_steps(steps));
    return Outcome(ok=True, id=jid(r));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe isn't one of yours.");
    }
    problem = check_recipe(name, servings, id);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    r.name = name.strip();
    r.servings = servings;
    r.steps = clean_steps(steps);
    return Outcome(ok=True, id=id);
}

impl delete_recipe(id: str) -> Outcome {
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe isn't one of yours.");
    }
    users = sorted([u.name for u in [r <-:UsesRecipe:<-]]);
    if users {
        return Outcome(
            ok=False, error=f"{r.name} is used in {', '.join(users)}. Remove it there first."
        );
    }
    for m in [r <-:Cooks:<-] {
        remove(m);
    }
    del r;
    return Outcome(ok=True, id=id);
}

impl recipe_detail(id: str) -> RecipeDetail | None {
    r = find_recipe(id);
    if r is None {
        return None;
    }
    memo: dict[str, float] = {};
    total = batch_cost(r, memo);
    return RecipeDetail(
        id=id,
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=use_views(r, memo),
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergen_sources(r),
        used_in=users_of(r),
    );
}

impl add_use(recipe_id: str, kind: str, target_id: str, quantity: float) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe isn't one of yours.");
    }
    if quantity <= 0 {
        return Outcome(ok=False, error="The quantity must be more than zero.");
    }
    if kind == "ingredient" {
        ing = find_ingredient(target_id);
        if ing is None {
            return Outcome(ok=False, error="That ingredient isn't in your larder.");
        }
        for e in [edge r ->:UsesIngredient:->] {
            if jid([e -->][0]) == target_id {
                e.qty = e.qty + quantity;
                return Outcome(ok=True, id=jid(e));
            }
        }
        r +>:UsesIngredient(qty=quantity):+> ing;
        return Outcome(ok=True, id=jid([edge r ->:UsesIngredient:->][-1]));
    }
    if kind != "recipe" {
        return Outcome(ok=False, error="A use is an ingredient or a recipe.");
    }
    sub = find_recipe(target_id);
    if sub is None {
        return Outcome(ok=False, error="That recipe isn't one of yours.");
    }
    if jid(sub) == jid(r) {
        return Outcome(
            ok=False,
            error=f"{r.name} can't use itself: that would make a loop ({r.name} → {r.name}).",
        );
    }
    loop = path_down(sub, r, set());
    if len(loop) > 0 {
        names = [r.name] + [x.name for x in loop];
        return Outcome(
            ok=False,
            error=f"{r.name} can't use {sub.name}: {sub.name} already uses {r.name}, so it would "
                f"make a loop: {' → '.join(names)}.",
        );
    }
    for u in [edge r ->:UsesRecipe:->] {
        if jid([u -->][0]) == target_id {
            u.qty = u.qty + quantity;
            return Outcome(ok=True, id=jid(u));
        }
    }
    r +>:UsesRecipe(qty=quantity):+> sub;
    return Outcome(ok=True, id=jid([edge r ->:UsesRecipe:->][-1]));
}

impl set_use_quantity(recipe_id: str, use_id: str, quantity: float) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe isn't one of yours.");
    }
    if quantity <= 0 {
        return Outcome(ok=False, error="The quantity must be more than zero.");
    }
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            e.qty = quantity;
            return Outcome(ok=True, id=use_id);
        }
    }
    for u in [edge r ->:UsesRecipe:->] {
        if jid(u) == use_id {
            u.qty = quantity;
            return Outcome(ok=True, id=use_id);
        }
    }
    return Outcome(ok=False, error="That use isn't part of this recipe.");
}

impl remove_use(recipe_id: str, use_id: str) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe isn't one of yours.");
    }
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            del e;
            return Outcome(ok=True, id=use_id);
        }
    }
    for u in [edge r ->:UsesRecipe:->] {
        if jid(u) == use_id {
            del u;
            return Outcome(ok=True, id=use_id);
        }
    }
    return Outcome(ok=False, error="That use isn't part of this recipe.");
}

impl find_meal(id: str) -> Meal | None {
    for m in [root --> [?:Meal]] {
        if jid(m) == id {
            return m;
        }
    }
    return None;
}

impl expand(
    r: Recipe,
    factor: float,
    dish: str,
    amounts: dict[str, float],
    dishes: dict[str, list[str]],
    found: dict[str, Ingredient],
    depth: int,
) {
    if depth > 50 {
        return;
    }
    for e in [edge r ->:UsesIngredient:->] {
        for ing in [e -->] {
            key = jid(ing);
            found[key] = ing;
            amounts[key] = amounts.get(key, 0.0) + e.qty * factor;
            if key not in dishes {
                dishes[key] = [];
            }
            if dish not in dishes[key] {
                dishes[key].append(dish);
            }
        }
    }
    for u in [edge r ->:UsesRecipe:->] {
        for sub in [u -->] {
            expand(
                sub, factor * u.qty / max(sub.servings, 1), dish, amounts, dishes, found, depth + 1
            );
        }
    }
}

impl list_meals -> list[MealView] {
    memo: dict[str, float] = {};
    views: list[MealView] = [];
    for m in [root --> [?:Meal]] {
        for r in [m ->:Cooks:->] {
            views.append(
                MealView(
                    id=jid(m),
                    day=m.day,
                    recipe_id=jid(r),
                    recipe_name=r.name,
                    servings=m.servings,
                    cost=batch_cost(r, memo) * m.servings / max(r.servings, 1),
                    allergens=allergens_of(r),
                ),
            );
        }
    }
    return views;
}

impl add_meal(day: int, recipe_id: str, servings: int) -> Outcome {
    if day < 0 or day > 6 {
        return Outcome(ok=False, error="Pick a day of the week.");
    }
    if servings < 1 {
        return Outcome(ok=False, error="Plan at least one serving.");
    }
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe isn't one of yours.");
    }
    m = root ++> Meal(day=day, servings=servings);
    m +>:Cooks:+> r;
    return Outcome(ok=True, id=jid(m));
}

impl set_meal_servings(id: str, servings: int) -> Outcome {
    if servings < 1 {
        return Outcome(ok=False, error="Plan at least one serving.");
    }
    m = find_meal(id);
    if m is None {
        return Outcome(ok=False, error="That meal isn't in your plan.");
    }
    m.servings = servings;
    return Outcome(ok=True, id=id);
}

impl remove_meal(id: str) -> Outcome {
    m = find_meal(id);
    if m is None {
        return Outcome(ok=False, error="That meal isn't in your plan.");
    }
    del m;
    return Outcome(ok=True, id=id);
}

impl shopping_list -> ShoppingList {
    amounts: dict[str, float] = {};
    dishes: dict[str, list[str]] = {};
    found: dict[str, Ingredient] = {};
    meals = 0;
    for m in [root --> [?:Meal]] {
        for r in [m ->:Cooks:->] {
            meals += 1;
            expand(r, m.servings / max(r.servings, 1), r.name, amounts, dishes, found, 0);
        }
    }
    lines: list[ShoppingLine] = [];
    total = 0.0;
    for (key, qty) in amounts.items() {
        ing = found[key];
        cost = qty * ing.price;
        total += cost;
        lines.append(
            ShoppingLine(
                id=key,
                name=ing.name,
                unit=ing.unit,
                quantity=qty,
                cost=cost,
                dishes=sorted(dishes[key]),
            ),
        );
    }
    return ShoppingList(
        lines=sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() }),
        total=total,
        meals=meals,
    );
}
