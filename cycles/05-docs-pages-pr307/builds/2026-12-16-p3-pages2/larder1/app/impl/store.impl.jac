impl ingredient_problem(name: str, unit: str, price: float, allergens: list[str]) -> str {
    if name.strip() == "" {
        return "Give the ingredient a name.";
    }
    if unit not in UNITS {
        return f"The unit must be one of {', '.join(UNITS)}.";
    }
    if price < 0 {
        return "The price can't be negative.";
    }
    for a in allergens {
        if a not in ALLERGENS {
            return f"'{a}' is not an allergen Larder knows.";
        }
    }
    return "";
}

impl ingredient_named(name: str, except_id: str = "") -> Ingredient | None {
    wanted = name.strip().lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.lower() == wanted and jid(i) != except_id {
            return i;
        }
    }
    return None;
}

impl my_ingredient(id: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl view_ingredient(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=[a for a in ALLERGENS if a in i.allergens],
        used_by=sorted([r.name for r in [i <-:UsesIngredient:<-]]),
    );
}

impl recipe_problem(name: str, servings: int, steps: list[str]) -> str {
    if name.strip() == "" {
        return "Give the recipe a name.";
    }
    if servings < 1 {
        return "A recipe makes at least one serving.";
    }
    return "";
}

impl recipe_named(name: str, except_id: str = "") -> Recipe | None {
    wanted = name.strip().lower();
    for r in [root --> [?:Recipe]] {
        if r.name.lower() == wanted and jid(r) != except_id {
            return r;
        }
    }
    return None;
}

impl my_recipe(id: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl loop_through(user: Recipe, used: Recipe) -> list[str] {
    if jid(user) == jid(used) {
        return [user.name, user.name];
    }
    path = path_between(used, user, set());
    if len(path) == 0 {
        return [];
    }
    return [user.name] + [r.name for r in path];
}

impl path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe] {
    if jid(start) == jid(goal) {
        return [start];
    }
    seen.add(jid(start));
    for nxt in [start ->:UsesRecipe:->] {
        if jid(nxt) not in seen {
            rest = path_between(nxt, goal, seen);
            if len(rest) > 0 {
                return [start] + rest;
            }
        }
    }
    return [];
}

impl total_cost(r: Recipe) -> float {
    cost = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        cost += e.quantity * i.price;
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [link -->][0];
        cost += link.servings * serving_cost(sub);
    }
    return cost;
}

impl serving_cost(r: Recipe) -> float {
    return total_cost(r) / max(r.servings, 1);
}

impl allergen_paths(r: Recipe) -> list[list[str]] {
    found: list[list[str]] = [];
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            found.append([a, i.name]);
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        for p in allergen_paths(sub) {
            found.append([p[0], sub.name] + p[1:]);
        }
    }
    return found;
}

impl allergens_of(r: Recipe) -> list[str] {
    present = {p[0] for p in allergen_paths(r)};
    return [a for a in ALLERGENS if a in present];
}

impl allergen_sources(r: Recipe) -> list[AllergenSource] {
    paths = allergen_paths(r);
    sources: list[AllergenSource] = [];
    for a in ALLERGENS {
        mine = [p for p in paths if p[0] == a];
        if len(mine) == 0 {
            continue;
        }
        via: list[str] = [];
        shown: list[str] = [];
        for p in mine {
            bringer = p[1] if len(p) > 2 else "";
            if bringer not in via {
                via.append(bringer);
            }
            line = " → ".join(p[1:]);
            if line not in shown {
                shown.append(line);
            }
        }
        sources.append(AllergenSource(allergen=a, via=via, paths=shown));
    }
    return sources;
}

impl UsedIn.at_recipe with Recipe entry {
    for p in [here <-:UsesRecipe:<-] {
        if jid(p) in self.seen {
            continue;
        }
        self.seen.add(jid(p));
        direct = jid(here) == self.start;
        self.found.append(
            UsedInView(id=jid(p), name=p.name, direct=direct, through="" if direct else here.name)
        );
        visit p;
    }
}

impl used_in(r: Recipe) -> list[UsedInView] {
    w = r spawn UsedIn(start=jid(r), seen={jid(r)});
    return w.found;
}

impl add_ingredients(r: Recipe, batches: float, totals: dict[str, float]) {
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        totals[jid(i)] = totals.get(jid(i), 0.0) + e.quantity * batches;
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [link -->][0];
        add_ingredients(sub, batches * link.servings / max(sub.servings, 1), totals);
    }
}

impl view_uses(r: Recipe) -> list[UseView] {
    uses: list[UseView] = [];
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        uses.append(
            UseView(
                id=jid(e),
                kind="ingredient",
                target=jid(i),
                name=i.name,
                quantity=e.quantity,
                unit=i.unit,
                cost=e.quantity * i.price,
                allergens=[a for a in ALLERGENS if a in i.allergens],
            ),
        );
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [link -->][0];
        uses.append(
            UseView(
                id=jid(link),
                kind="recipe",
                target=jid(sub),
                name=sub.name,
                quantity=link.servings,
                unit="serving" if link.servings == 1 else "servings",
                cost=link.servings * serving_cost(sub),
                allergens=allergens_of(sub),
            ),
        );
    }
    return uses;
}

impl summarize(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r),
        allergens=allergens_of(r),
        uses=len([r -->]),
    );
}

impl detail(r: Recipe) -> RecipeDetail {
    total = total_cost(r);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=view_uses(r),
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergen_sources(r),
        used_in=used_in(r),
    );
}
