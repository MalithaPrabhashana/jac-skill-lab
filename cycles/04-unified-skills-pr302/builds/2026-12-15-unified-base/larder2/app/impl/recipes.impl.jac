impl my_recipes -> list[Recipe] {
    return [root --> [?:Recipe]];
}

impl find_recipe(id: str) -> Recipe {
    for r in my_recipes() {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe is not in your larder.");
}

impl recipe_named(name: str) -> Recipe | None {
    key = name.lower();
    for r in my_recipes() {
        if r.name.lower() == key {
            return r;
        }
    }
    return None;
}

impl check_servings(servings: int) -> int {
    if servings < 1 or servings > 1000 {
        raise RemoteRejected(detail="Servings must be a whole number from 1 to 1000.");
    }
    return servings;
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl ingredient_quantity(r: Recipe, i: Ingredient) -> float {
    total = 0.0;
    for e in [edge r ->:UsesIngredient:-> i] {
        total += e.quantity;
    }
    return total;
}

impl recipe_servings(r: Recipe, sub: Recipe) -> float {
    total = 0.0;
    for e in [edge r ->:UsesRecipe:-> sub] {
        total += e.servings;
    }
    return total;
}

impl total_cost(r: Recipe, memo: dict[str, float]) -> float {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    memo[key] = 0.0;
    total = 0.0;
    for i in [r ->:UsesIngredient:->] {
        total += ingredient_quantity(r, i) * i.price;
    }
    for sub in [r ->:UsesRecipe:->] {
        total += recipe_servings(r, sub) * total_cost(sub, memo) / float(sub.servings);
    }
    memo[key] = total;
    return total;
}

impl allergen_chains(
    r: Recipe, memo: dict[str, dict[str, list[list[str]]]]
) -> dict[str, list[list[str]]] {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    empty: dict[str, list[list[str]]] = {};
    memo[key] = empty;
    found: dict[str, list[list[str]]] = {};
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            if a not in found {
                found[a] = [];
            }
            found[a].append([i.name]);
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        inner = allergen_chains(sub, memo);
        for (a, chains) in inner.items() {
            if a not in found {
                found[a] = [];
            }
            for c in chains {
                if len(found[a]) < 30 {
                    found[a].append([sub.name] + c);
                }
            }
        }
    }
    memo[key] = found;
    return found;
}

impl loop_through(start: Recipe, target: Recipe) -> list[Recipe] {
    if jid(start) == jid(target) {
        return [start];
    }
    seen: set[str] = {jid(start)};
    stack: list[list[Recipe]] = [[start]];
    while len(stack) > 0 {
        path = stack.pop();
        for nxt in [path[-1] ->:UsesRecipe:->] {
            if jid(nxt) == jid(target) {
                return path + [nxt];
            }
            if jid(nxt) not in seen {
                seen.add(jid(nxt));
                stack.append(path + [nxt]);
            }
        }
    }
    return [];
}

impl users_of(r: Recipe) -> list[UsedIn] {
    found: list[UsedIn] = [];
    seen: set[str] = {jid(r)};
    queue: list[list[Recipe]] = [[r]];
    while len(queue) > 0 {
        path = queue.pop(0);
        for parent in [path[-1] <-:UsesRecipe:<-] {
            if jid(parent) in seen {
                continue;
            }
            seen.add(jid(parent));
            longer = path + [parent];
            names = [p.name for p in longer];
            names.reverse();
            found.append(
                UsedIn(
                    id=jid(parent), name=parent.name, depth=len(longer) - 1, chain=" → ".join(names)
                ),
            );
            queue.append(longer);
        }
    }
    return found;
}

impl summary(r: Recipe) -> RecipeSummary {
    cost = total_cost(r, {});
    chains = allergen_chains(r, {});
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=cost / float(r.servings),
        allergens=[a for a in ALLERGENS if a in chains],
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
    );
}

impl detail(r: Recipe) -> RecipeDetail {
    costs: dict[str, float] = {};
    memo: dict[str, dict[str, list[list[str]]]] = {};
    uses: list[UseInfo] = [];
    for i in [r ->:UsesIngredient:->] {
        q = ingredient_quantity(r, i);
        uses.append(
            UseInfo(
                kind="ingredient",
                id=jid(i),
                name=i.name,
                quantity=q,
                unit=i.unit,
                cost=q * i.price,
                allergens=i.allergens,
            ),
        );
    }
    for sub in [r ->:UsesRecipe:->] {
        s = recipe_servings(r, sub);
        inner = allergen_chains(sub, memo);
        uses.append(
            UseInfo(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                quantity=s,
                unit="servings",
                cost=s * total_cost(sub, costs) / float(sub.servings),
                allergens=[a for a in ALLERGENS if a in inner],
            ),
        );
    }
    total = total_cost(r, costs);
    mine = allergen_chains(r, memo);
    sources: list[AllergenSource] = [];
    for a in ALLERGENS {
        if a not in mine {
            continue;
        }
        direct = sorted([i.name for i in [r ->:UsesIngredient:->] if a in i.allergens]);
        via: list[Carrier] = [];
        for sub in [r ->:UsesRecipe:->] {
            inner = allergen_chains(sub, memo);
            if a in inner {
                via.append(
                    Carrier(
                        id=jid(sub),
                        name=sub.name,
                        chains=[" → ".join([sub.name] + c) for c in inner[a]],
                    ),
                );
            }
        }
        sources.append(AllergenSource(allergen=a, direct=direct, via=via));
    }
    choices: list[Choice] = [];
    for i in sorted(my_ingredients(), key=lambda (x: Ingredient) -> str { x.name.lower() }) {
        choices.append(Choice(kind="ingredient", id=jid(i), name=i.name, unit=i.unit));
    }
    for other in sorted(my_recipes(), key=lambda (x: Recipe) -> str { x.name.lower() }) {
        if jid(other) != jid(r) {
            choices.append(Choice(kind="recipe", id=jid(other), name=other.name, unit="servings"));
        }
    }
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        cost_total=total,
        cost_per_serving=total / float(r.servings),
        allergens=sources,
        used_in=users_of(r),
        choices=choices,
    );
}

impl expand(
    r: Recipe, servings: float, totals: dict[str, float], found: dict[str, Ingredient], depth: int
) {
    if depth > 64 {
        return;
    }
    factor = servings / float(r.servings);
    for i in [r ->:UsesIngredient:->] {
        key = jid(i);
        found[key] = i;
        totals[key] = totals.get(key, 0.0) + ingredient_quantity(r, i) * factor;
    }
    for sub in [r ->:UsesRecipe:->] {
        expand(sub, recipe_servings(r, sub) * factor, totals, found, depth + 1);
    }
}

impl list_recipes -> list[RecipeSummary] {
    items = sorted(my_recipes(), key=lambda (r: Recipe) -> str { r.name.lower() });
    return [summary(r) for r in items];
}

impl get_recipe(id: str) -> RecipeDetail {
    return detail(find_recipe(id));
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary {
    text = clean_name(name);
    if recipe_named(text) is not None {
        raise RemoteRejected(detail=f"You already have a recipe called '{text}'.");
    }
    made = root ++> Recipe(name=text, servings=check_servings(servings), steps=clean_steps(steps));
    return summary(made);
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = find_recipe(id);
    text = clean_name(name);
    other = recipe_named(text);
    if other is not None and jid(other) != id {
        raise RemoteRejected(detail=f"You already have a recipe called '{text}'.");
    }
    r.name = text;
    r.servings = check_servings(servings);
    r.steps = clean_steps(steps);
    return detail(r);
}

impl delete_recipe(id: str) -> bool {
    r = find_recipe(id);
    users = sorted([p.name for p in [r <-:UsesRecipe:<-]]);
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"'{r.name}' is used in "
                + ", ".join(users)
                + ". Remove it from those recipes first.",
        );
    }
    for p in [r <-:Plans:<-] {
        remove(p);
    }
    remove(r);
    return True;
}

impl set_use(id: str, kind: str, target: str, quantity: float) -> RecipeDetail {
    r = find_recipe(id);
    if quantity <= 0.0 or quantity > 1000000.0 {
        raise RemoteRejected(detail="The quantity must be more than zero.");
    }
    if kind == "ingredient" {
        i = find_ingredient(target);
        kept = [edge r ->:UsesIngredient:-> i];
        if len(kept) > 0 {
            kept[0].quantity = quantity;
        } else {
            r +>:UsesIngredient(quantity=quantity):+> i;
        }
    } elif kind == "recipe" {
        sub = find_recipe(target);
        path = loop_through(sub, r);
        if len(path) > 0 {
            loop = " → ".join([r.name] + [p.name for p in path]);
            if jid(sub) == jid(r) {
                raise RemoteRejected(detail=f"'{r.name}' can't use itself: {loop}.");
            }
            raise RemoteRejected(
                detail=f"'{r.name}' can't use '{sub.name}': it would contain itself through the "
                    f"loop {loop}.",
            );
        }
        links = [edge r ->:UsesRecipe:-> sub];
        if len(links) > 0 {
            links[0].servings = quantity;
        } else {
            r +>:UsesRecipe(servings=quantity):+> sub;
        }
    } else {
        raise RemoteRejected(detail="A recipe uses an ingredient or another recipe.");
    }
    return detail(r);
}

impl remove_use(id: str, kind: str, target: str) -> RecipeDetail {
    r = find_recipe(id);
    if kind == "ingredient" {
        i = find_ingredient(target);
        r del ->:UsesIngredient:-> i;
    } else {
        sub = find_recipe(target);
        r del ->:UsesRecipe:-> sub;
    }
    return detail(r);
}
