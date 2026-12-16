impl clean_allergens(given: list[str]) -> list[str] {
    wanted = [a.strip().lower() for a in given];
    return [a for a in ALLERGENS if a in wanted];
}

impl ingredient_problem(name: str, unit: str, price: float) -> str {
    if name.strip() == "" {
        return "An ingredient needs a name.";
    }
    if len(name.strip()) > 80 {
        return "Keep the name under 80 characters.";
    }
    if unit not in UNITS {
        return "The unit must be g, ml or piece.";
    }
    if price < 0.0 {
        return "The price can't be negative.";
    }
    return "";
}

impl my_ingredients -> list[Ingredient] {
    found = [root --> [?:Ingredient]];
    return sorted(found, key=lambda (i: Ingredient) -> str { i.name.lower() });
}

impl my_ingredient(id: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl ingredient_named(called: str, skip_id: str = "") -> Ingredient | None {
    wanted = called.strip().lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.strip().lower() == wanted and jid(i) != skip_id {
            return i;
        }
    }
    return None;
}

impl ingredient_info(i: Ingredient) -> IngredientInfo {
    users = sorted([r.name for r in [i <-:UsesIngredient:<-]]);
    return IngredientInfo(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=list(i.allergens),
        used_in=users,
    );
}

impl ingredient_of(use: UsesIngredient) -> Ingredient {
    found: list[Ingredient] = [use -->];
    return found[0];
}

impl recipe_of(use: UsesRecipe) -> Recipe {
    found: list[Recipe] = [use -->];
    return found[0];
}

impl recipe_problem(name: str, servings: int) -> str {
    if name.strip() == "" {
        return "A recipe needs a name.";
    }
    if len(name.strip()) > 100 {
        return "Keep the name under 100 characters.";
    }
    if servings < 1 {
        return "A recipe makes at least 1 serving.";
    }
    if servings > 1000 {
        return "A recipe makes at most 1000 servings.";
    }
    return "";
}

impl my_recipes -> list[Recipe] {
    found = [root --> [?:Recipe]];
    return sorted(found, key=lambda (r: Recipe) -> str { r.name.lower() });
}

impl my_recipe(id: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl recipe_named(called: str, skip_id: str = "") -> Recipe | None {
    wanted = called.strip().lower();
    for r in [root --> [?:Recipe]] {
        if r.name.strip().lower() == wanted and jid(r) != skip_id {
            return r;
        }
    }
    return None;
}

impl loop_path(parent: Recipe, child: Recipe) -> list[str] {
    if jid(parent) == jid(child) {
        return [parent.name, parent.name];
    }
    target = jid(parent);
    seen: set[str] = set();
    trail: list[Recipe] = [child];
    stack: list[list[Recipe]] = [[child]];
    while stack {
        trail = stack.pop();
        last = trail[-1];
        if jid(last) in seen {
            continue;
        }
        seen.add(jid(last));
        for nxt in [last ->:UsesRecipe:->] {
            if jid(nxt) == target {
                return [parent.name] + [t.name for t in trail] + [parent.name];
            }
            if jid(nxt) not in seen {
                stack.append(trail + [nxt]);
            }
        }
    }
    return [];
}

impl total_cost(r: Recipe, memo: dict[str, float]) -> float {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    memo[key] = 0.0;
    total = 0.0;
    for use in [edge r ->:UsesIngredient:->] {
        total += use.quantity * ingredient_of(use).price;
    }
    for link in [edge r ->:UsesRecipe:->] {
        total += link.quantity * cost_per_serving(recipe_of(link), memo);
    }
    memo[key] = total;
    return total;
}

impl cost_per_serving(r: Recipe, memo: dict[str, float]) -> float {
    return total_cost(r, memo) / max(r.servings, 1);
}

impl allergen_sources(r: Recipe, memo: dict[str, list[AllergenSource]]) -> list[AllergenSource] {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    memo[key] = [];
    found: list[AllergenSource] = [];
    for ing in [r ->:UsesIngredient:->] {
        for a in ing.allergens {
            found.append(
                AllergenSource(allergen=a, via="", ingredient=ing.name, path=[r.name, ing.name])
            );
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        for s in allergen_sources(sub, memo) {
            found.append(
                AllergenSource(
                    allergen=s.allergen,
                    via=sub.name,
                    ingredient=s.ingredient,
                    path=[r.name] + s.path,
                ),
            );
        }
    }
    order = {a: n for (n, a) in enumerate(ALLERGENS)};
    found = sorted(
        found,
        key=lambda (s: AllergenSource) -> tuple[int, int, str] {
            (order.get(s.allergen, 99), len(s.path), " / ".join(s.path))
        },
    );
    memo[key] = found;
    return found;
}

impl allergens_of(sources: list[AllergenSource]) -> list[str] {
    present = {s.allergen for s in sources};
    return [a for a in ALLERGENS if a in present];
}

impl used_in(r: Recipe) -> list[UsedInEntry] {
    found: list[UsedInEntry] = [];
    seen: set[str] = {jid(r)};
    level: list[tuple[Recipe, list[str]]] = [(r, [r.name])];
    depth = 0;
    while level {
        depth += 1;
        nxt_level: list[tuple[Recipe, list[str]]] = [];
        for (current, trail) in level {
            for user in [current <-:UsesRecipe:<-] {
                if jid(user) in seen {
                    continue;
                }
                seen.add(jid(user));
                path = [user.name] + trail;
                found.append(UsedInEntry(id=jid(user), name=user.name, depth=depth, path=path));
                nxt_level.append((user, path));
            }
        }
        level = nxt_level;
    }
    return found;
}

impl expand(r: Recipe, batches: float, need: dict[str, float]) {
    for use in [edge r ->:UsesIngredient:->] {
        key = jid(ingredient_of(use));
        need[key] = need.get(key, 0.0) + use.quantity * batches;
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = recipe_of(link);
        expand(sub, batches * link.quantity / max(sub.servings, 1), need);
    }
}

impl use_lines(r: Recipe, memo: dict[str, float]) -> list[UseLine] {
    lines: list[UseLine] = [];
    for use in [edge r ->:UsesIngredient:->] {
        ing = ingredient_of(use);
        lines.append(
            UseLine(
                edge_id=jid(use),
                kind="ingredient",
                target_id=jid(ing),
                name=ing.name,
                quantity=use.quantity,
                unit=ing.unit,
                cost=use.quantity * ing.price,
            ),
        );
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = recipe_of(link);
        lines.append(
            UseLine(
                edge_id=jid(link),
                kind="recipe",
                target_id=jid(sub),
                name=sub.name,
                quantity=link.quantity,
                unit="servings",
                cost=link.quantity * cost_per_serving(sub, memo),
            ),
        );
    }
    return sorted(
        lines,
        key=lambda (u: UseLine) -> tuple[int, str] {
            (0 if u.kind == "recipe" else 1, u.name.lower())
        },
    );
}

impl recipe_summary(r: Recipe) -> RecipeSummary {
    costs: dict[str, float] = {};
    sources: dict[str, list[AllergenSource]] = {};
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=cost_per_serving(r, costs),
        allergens=allergens_of(allergen_sources(r, sources)),
        uses_count=len([edge r ->:UsesIngredient:->]) + len([edge r ->:UsesRecipe:->]),
    );
}

impl recipe_detail(r: Recipe) -> RecipeDetail {
    costs: dict[str, float] = {};
    memo: dict[str, list[AllergenSource]] = {};
    sources = allergen_sources(r, memo);
    total = total_cost(r, costs);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=use_lines(r, costs),
        cost_total=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergens_of(sources),
        sources=sources,
        used_in=used_in(r),
    );
}
