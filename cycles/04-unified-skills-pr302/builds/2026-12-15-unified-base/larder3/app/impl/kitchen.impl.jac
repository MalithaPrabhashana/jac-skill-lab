impl UsedIn.climb with Recipe entry {
    key = jid(here);
    if key in self.seen {
        return;
    }
    if len(self.seen) > 0 {
        self.found.append(here);
    }
    self.seen.add(key);
    visit [here <-:UsesRecipe:<-];
}

impl refuse(why: str) {
    raise RemoteRejected(detail=why);
}

impl clean_name(name: str) -> str {
    return " ".join(name.split());
}

impl check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> list[str] {
    if clean_name(name) == "" {
        refuse("An ingredient needs a name.");
    }
    if unit not in UNITS {
        refuse("The unit must be g, ml or piece.");
    }
    if price < 0 {
        refuse("The price can't be negative.");
    }
    for a in allergens {
        if a not in ALLERGENS {
            refuse(f"'{a}' is not an allergen Larder knows.");
        }
    }
    return ordered(allergens);
}

impl ordered(names: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in names];
}

impl my_ingredients -> list[Ingredient] {
    return sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
}

impl my_recipes -> list[Recipe] {
    return sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
}

impl find_ingredient(id: str) -> Ingredient {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    raise RemoteRejected(detail="That ingredient is not in your larder.");
}

impl find_recipe(id: str) -> Recipe {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe is not one of yours.");
}

impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=i.allergens,
        used_in=sorted([r.name for r in [i <-:UsesIngredient:<-]]),
    );
}

impl recipe_cost(r: Recipe, memo: dict[str, float]) -> float {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    total = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        total += e.qty * i.price;
    }
    for u in [edge r ->:UsesRecipe:->] {
        s: Recipe = [u -->][0];
        total += u.qty * per_serving(s, memo);
    }
    memo[key] = total;
    return total;
}

impl per_serving(r: Recipe, memo: dict[str, float]) -> float {
    return recipe_cost(r, memo) / max(r.servings, 1);
}

impl allergen_paths(r: Recipe, memo: dict[str, dict[str, list[str]]]) -> dict[str, list[str]] {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    found: dict[str, list[str]] = {};
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            if a not in found {
                found[a] = [i.name];
            }
        }
    }
    for s in [r ->:UsesRecipe:->] {
        for (a, p) in allergen_paths(s, memo).items() {
            route = [s.name] + p;
            if a not in found or len(route) < len(found[a]) {
                found[a] = route;
            }
        }
    }
    memo[key] = found;
    return found;
}

impl path_to(start: Recipe, goal: Recipe) -> list[Recipe] {
    came: dict[str, Recipe] = {};
    seen: set[str] = {jid(start)};
    queue: list[Recipe] = [start];
    while len(queue) > 0 {
        cur = queue.pop(0);
        if cur is goal {
            route: list[Recipe] = [cur];
            while jid(route[-1]) in came {
                route.append(came[jid(route[-1])]);
            }
            route.reverse();
            return route;
        }
        for nxt in [cur ->:UsesRecipe:->] {
            if jid(nxt) not in seen {
                seen.add(jid(nxt));
                came[jid(nxt)] = cur;
                queue.append(nxt);
            }
        }
    }
    return [];
}

impl users_of(r: Recipe) -> list[Recipe] {
    w = r spawn UsedIn();
    return sorted(w.found, key=lambda (x: Recipe) -> str { x.name.lower() });
}

impl expand(r: Recipe, servings: float, into: dict[str, float]) {
    scale = servings / max(r.servings, 1);
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        into[jid(i)] = into.get(jid(i), 0.0) + e.qty * scale;
    }
    for u in [edge r ->:UsesRecipe:->] {
        s: Recipe = [u -->][0];
        expand(s, u.qty * scale, into);
    }
}

impl carriers(r: Recipe, allergen: str) -> list[list[str]] {
    found: dict[str, list[str]] = {};
    for i in [r ->:UsesIngredient:->] {
        if allergen in i.allergens {
            found[i.name.lower()] = [i.name];
        }
    }
    for s in [r ->:UsesRecipe:->] {
        for p in carriers(s, allergen) {
            key = p[-1].lower();
            route = [s.name] + p;
            if key not in found or len(route) < len(found[key]) {
                found[key] = route;
            }
        }
    }
    best: dict[str, list[str]] = {};
    for p in found.values() {
        key = p[-1].lower();
        if key not in best or len(p) < len(best[key]) {
            best[key] = p;
        }
    }
    return sorted(best.values(), key=lambda (p: list[str]) -> str { p[-1].lower() });
}

impl summary(
    r: Recipe, costs: dict[str, float], held: dict[str, dict[str, list[str]]]
) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=per_serving(r, costs),
        allergens=ordered(list(allergen_paths(r, held).keys())),
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
    );
}

impl detail(r: Recipe) -> RecipeDetail {
    costs: dict[str, float] = {};
    held: dict[str, dict[str, list[str]]] = {};
    uses: list[UseView] = [];
    sources: list[AllergenSource] = [];
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        uses.append(
            UseView(
                kind="ingredient",
                id=jid(i),
                name=i.name,
                qty=e.qty,
                unit=i.unit,
                cost=e.qty * i.price,
                allergens=i.allergens,
            ),
        );
        for a in i.allergens {
            sources.append(
                AllergenSource(
                    allergen=a, via_kind="ingredient", via_id=jid(i), via_name=i.name, path=[i.name]
                ),
            );
        }
    }
    for u in [edge r ->:UsesRecipe:->] {
        s: Recipe = [u -->][0];
        inside = allergen_paths(s, held);
        uses.append(
            UseView(
                kind="recipe",
                id=jid(s),
                name=s.name,
                qty=u.qty,
                unit="serving" if u.qty == 1 else "servings",
                cost=u.qty * per_serving(s, costs),
                allergens=ordered(list(inside.keys())),
            ),
        );
        for (a, p) in inside.items() {
            sources.append(
                AllergenSource(
                    allergen=a, via_kind="recipe", via_id=jid(s), via_name=s.name, path=[s.name] + p
                ),
            );
        }
    }
    uses.sort(key=lambda (u: UseView) -> str { u.kind + u.name.lower() });
    sources.sort(
        key=lambda (x: AllergenSource) -> str {
            str(ALLERGENS.index(x.allergen)) + x.via_name.lower()
        },
    );
    total = recipe_cost(r, costs);
    direct = [jid(x) for x in [r <-:UsesRecipe:<-]];
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=ordered(list(allergen_paths(r, held).keys())),
        sources=sources,
        used_in=[RecipeRef(id=jid(x), name=x.name, direct=jid(x) in direct) for x in users_of(r)],
    );
}

impl check_recipe(name: str, servings: int) -> str {
    called = clean_name(name);
    if called == "" {
        refuse("A recipe needs a name.");
    }
    if servings < 1 {
        refuse("A recipe makes at least one serving.");
    }
    return called;
}

impl list_ingredients -> list[IngredientView] {
    return [ingredient_view(i) for i in my_ingredients()];
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientView {
    picked = check_ingredient(name, unit, price, allergens);
    called = clean_name(name);
    for other in [root --> [?:Ingredient]] {
        if other.name.lower() == called.lower() {
            refuse(f"'{called}' is already in your larder.");
        }
    }
    i = root ++> Ingredient(name=called, unit=unit, price=price, allergens=picked);
    return ingredient_view(i);
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView {
    i = find_ingredient(id);
    picked = check_ingredient(name, unit, price, allergens);
    called = clean_name(name);
    for other in [root --> [?:Ingredient]] {
        if other is not i and other.name.lower() == called.lower() {
            refuse(f"'{called}' is already in your larder.");
        }
    }
    i.name = called;
    i.unit = unit;
    i.price = price;
    i.allergens = picked;
    return ingredient_view(i);
}

impl delete_ingredient(id: str) {
    i = find_ingredient(id);
    users = sorted([r.name for r in [i <-:UsesIngredient:<-]]);
    if len(users) > 0 {
        refuse(f"{i.name} is used in {', '.join(users)}. Take it out of those recipes first.");
    }
    del i;
}

impl list_recipes -> list[RecipeSummary] {
    costs: dict[str, float] = {};
    held: dict[str, dict[str, list[str]]] = {};
    return [summary(r, costs, held) for r in my_recipes()];
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> RecipeDetail {
    called = check_recipe(name, servings);
    for other in [root --> [?:Recipe]] {
        if other.name.lower() == called.lower() {
            refuse(f"You already have a recipe called '{other.name}'.");
        }
    }
    r = root ++> Recipe(
        name=called, servings=servings, steps=[s.strip() for s in steps if s.strip() != ""]
    );
    return detail(r);
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = find_recipe(id);
    called = check_recipe(name, servings);
    for other in [root --> [?:Recipe]] {
        if other is not r and other.name.lower() == called.lower() {
            refuse(f"You already have a recipe called '{other.name}'.");
        }
    }
    r.name = called;
    r.servings = servings;
    r.steps = [s.strip() for s in steps if s.strip() != ""];
    return detail(r);
}

impl delete_recipe(id: str) {
    r = find_recipe(id);
    users = sorted([x.name for x in [r <-:UsesRecipe:<-]]);
    if len(users) > 0 {
        refuse(f"{r.name} is used in {', '.join(users)}. Take it out of those recipes first.");
    }
    del r;
}

impl get_recipe(id: str) -> RecipeDetail {
    return detail(find_recipe(id));
}

impl set_use(recipe_id: str, kind: str, item_id: str, qty: float) -> RecipeDetail {
    r = find_recipe(recipe_id);
    if qty <= 0 {
        refuse("The quantity must be more than zero.");
    }
    if kind == "ingredient" {
        i = find_ingredient(item_id);
        for e in [edge r ->:UsesIngredient:->] {
            if [e -->][0] is i {
                e.qty = qty;
                return detail(r);
            }
        }
        r +>:UsesIngredient(qty=qty):+> i;
        return detail(r);
    }
    if kind != "recipe" {
        refuse("A recipe uses an ingredient or another recipe.");
    }
    s = find_recipe(item_id);
    if s is r {
        refuse(f"{r.name} can't use itself.");
    }
    loop = path_to(s, r);
    if len(loop) > 0 {
        names = " → ".join([r.name] + [x.name for x in loop]);
        refuse(f"{r.name} can't use {s.name}: that would make a loop, {names}.");
    }
    for u in [edge r ->:UsesRecipe:->] {
        if [u -->][0] is s {
            u.qty = qty;
            return detail(r);
        }
    }
    r +>:UsesRecipe(qty=qty):+> s;
    return detail(r);
}

impl remove_use(recipe_id: str, kind: str, item_id: str) -> RecipeDetail {
    r = find_recipe(recipe_id);
    if kind == "ingredient" {
        i = find_ingredient(item_id);
        r del ->:UsesIngredient:-> i;
    } else {
        s = find_recipe(item_id);
        r del ->:UsesRecipe:-> s;
    }
    return detail(r);
}
