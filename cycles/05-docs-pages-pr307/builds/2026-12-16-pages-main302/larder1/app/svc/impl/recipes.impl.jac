impl UsedIn.climb with Recipe entry {
    level = self.depth.get(jid(here), 0);
    for parent in [here <-:UsesRecipe:<-] {
        key = jid(parent);
        if key not in self.depth and key != self.start {
            self.depth[key] = level + 1;
            self.found.append(UsedInView(id=key, name=parent.name, depth=level + 1, via=here.name));
            visit parent;
        }
    }
}

impl ingredient_qty(r: Recipe, ing: Ingredient) -> float {
    total = 0.0;
    for e in [edge r ->:UsesIngredient:-> ing] {
        total += e.qty;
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
    total = 0.0;
    for ing in [r ->:UsesIngredient:->] {
        total += ingredient_qty(r, ing) * ing.price;
    }
    for sub in [r ->:UsesRecipe:->] {
        total += recipe_servings(r, sub) * serving_cost(sub, memo);
    }
    memo[key] = total;
    return total;
}

impl serving_cost(r: Recipe, memo: dict[str, float]) -> float {
    return total_cost(r, memo) / max(r.servings, 1);
}

impl reach(r: Recipe, memo: dict[str, dict[str, Reach]]) -> dict[str, Reach] {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    out: dict[str, Reach] = {};
    for ing in [r ->:UsesIngredient:->] {
        for a in ing.allergens {
            if a not in out {
                out[a] = Reach(path=[ing.name], leaves=[ing.name]);
            } elif ing.name not in out[a].leaves {
                out[a].leaves.append(ing.name);
            }
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        for (a, found) in reach(sub, memo).items() {
            if a not in out {
                out[a] = Reach(path=[sub.name] + found.path, leaves=list(found.leaves));
            } else {
                for leaf in found.leaves {
                    if leaf not in out[a].leaves {
                        out[a].leaves.append(leaf);
                    }
                }
            }
        }
    }
    memo[key] = out;
    return out;
}

impl allergens_of(r: Recipe, memo: dict[str, dict[str, Reach]]) -> list[str] {
    found = reach(r, memo);
    return [a for a in ALLERGENS if a in found];
}

impl trace_allergens(r: Recipe) -> list[AllergenTrace] {
    memo: dict[str, dict[str, Reach]] = {};
    traces: list[AllergenTrace] = [];
    for a in allergens_of(r, memo) {
        sources: list[AllergenSource] = [];
        for ing in [r ->:UsesIngredient:->] {
            if a in ing.allergens {
                sources.append(
                    AllergenSource(
                        kind="ingredient",
                        id=jid(ing),
                        name=ing.name,
                        path=[ing.name],
                        ingredients=[ing.name],
                    ),
                );
            }
        }
        for sub in [r ->:UsesRecipe:->] {
            inner = reach(sub, memo);
            if a in inner {
                sources.append(
                    AllergenSource(
                        kind="recipe",
                        id=jid(sub),
                        name=sub.name,
                        path=[sub.name] + inner[a].path,
                        ingredients=sorted(inner[a].leaves),
                    ),
                );
            }
        }
        traces.append(AllergenTrace(allergen=a, sources=sources));
    }
    return traces;
}

impl path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe] {
    if jid(start) == jid(goal) {
        return [start];
    }
    seen.add(jid(start));
    for sub in [start ->:UsesRecipe:->] {
        if jid(sub) not in seen {
            rest = path_between(sub, goal, seen);
            if rest {
                return [start] + rest;
            }
        }
    }
    return [];
}

impl loop_if_used(parent: Recipe, child: Recipe) -> list[str] {
    if jid(parent) == jid(child) {
        return [parent.name, parent.name];
    }
    back = path_between(child, parent, set());
    if not back {
        return [];
    }
    return [parent.name] + [r.name for r in back];
}

impl used_in(r: Recipe) -> list[UsedInView] {
    w = r spawn UsedIn(start=jid(r));
    return w.found;
}

impl summary(
    r: Recipe, costs: dict[str, float], found: dict[str, dict[str, Reach]]
) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r, costs),
        allergens=allergens_of(r, found),
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
        used_by=len([r <-:UsesRecipe:<-]),
    );
}

impl detail(r: Recipe) -> RecipeDetail {
    costs: dict[str, float] = {};
    found: dict[str, dict[str, Reach]] = {};
    uses: list[UseView] = [];
    for ing in [r ->:UsesIngredient:->] {
        qty = ingredient_qty(r, ing);
        uses.append(
            UseView(
                kind="ingredient",
                id=jid(ing),
                name=ing.name,
                qty=qty,
                unit=ing.unit,
                cost=qty * ing.price,
                allergens=[a for a in ALLERGENS if a in ing.allergens],
            ),
        );
    }
    for sub in [r ->:UsesRecipe:->] {
        qty = recipe_servings(r, sub);
        uses.append(
            UseView(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                qty=qty,
                unit="serving",
                cost=qty * serving_cost(sub, costs),
                allergens=allergens_of(sub, found),
            ),
        );
    }
    total = total_cost(r, costs);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=uses,
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=trace_allergens(r),
        used_in=sorted(used_in(r), key=lambda (u: UsedInView) -> int { u.depth }),
    );
}

impl check_recipe(data: RecipeInput, id: str) -> str {
    name = data.name.strip();
    if name == "" {
        return "Give the recipe a name.";
    }
    if len(name) > 100 {
        return "Keep the name under 100 characters.";
    }
    if data.servings < 1 or data.servings > 1000 {
        return "A recipe makes between 1 and 1000 servings.";
    }
    same = recipe_named(name);
    if same is not None and jid(same) != id {
        return f"You already have a recipe called {same.name}.";
    }
    return "";
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl list_recipes -> list[RecipeSummary] {
    costs: dict[str, float] = {};
    found: dict[str, dict[str, Reach]] = {};
    items = [summary(r, costs, found) for r in [root --> [?:Recipe]]];
    return sorted(items, key=lambda (s: RecipeSummary) -> str { s.name.lower() });
}

impl get_recipe(id: str) -> RecipeDetail | None {
    r = find_recipe(id);
    if r is None {
        return None;
    }
    return detail(r);
}

impl save_recipe(id: str, data: RecipeInput) -> Outcome {
    problem = check_recipe(data, id);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if id == "" {
        made = root ++> Recipe(
            name=data.name.strip(), servings=data.servings, steps=clean_steps(data.steps)
        );
        return Outcome(id=jid(made));
    }
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe is no longer in your larder.");
    }
    r.name = data.name.strip();
    r.servings = data.servings;
    r.steps = clean_steps(data.steps);
    return Outcome(id=id);
}

impl delete_recipe(id: str) -> Outcome {
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe is no longer in your larder.");
    }
    users = sorted([p.name for p in [r <-:UsesRecipe:<-]]);
    if users {
        return Outcome(
            ok=False,
            error=f"{r.name} is used in {', '.join(users)}. Take it out of those recipes first.",
        );
    }
    for planned in [r <-:Cooks:<-] {
        remove(planned);
    }
    remove(r);
    return Outcome(id=id);
}

impl set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is no longer in your larder.");
    }
    if qty <= 0.0 {
        return Outcome(ok=False, error="The quantity must be more than zero.");
    }
    if kind == "ingredient" {
        ing = find_ingredient(target_id);
        if ing is None {
            return Outcome(ok=False, error="Pick an ingredient from your larder.");
        }
        r del ->:UsesIngredient:-> ing;
        r +>:UsesIngredient(qty=qty):+> ing;
        return Outcome(id=target_id);
    }
    if kind == "recipe" {
        sub = find_recipe(target_id);
        if sub is None {
            return Outcome(ok=False, error="Pick a recipe from your larder.");
        }
        loop = loop_if_used(r, sub);
        if loop {
            if len(loop) == 2 {
                return Outcome(ok=False, error=f"{r.name} can't use itself.");
            }
            return Outcome(
                ok=False,
                error=f"That would make a loop: {' → '.join(loop)}. A recipe can't contain itself.",
            );
        }
        r del ->:UsesRecipe:-> sub;
        r +>:UsesRecipe(servings=qty):+> sub;
        return Outcome(id=target_id);
    }
    return Outcome(ok=False, error="A recipe uses an ingredient or another recipe.");
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is no longer in your larder.");
    }
    if kind == "ingredient" {
        ing = find_ingredient(target_id);
        if ing is not None {
            r del ->:UsesIngredient:-> ing;
        }
    } else {
        sub = find_recipe(target_id);
        if sub is not None {
            r del ->:UsesRecipe:-> sub;
        }
    }
    return Outcome(id=target_id);
}

impl use_choices -> list[Choice] {
    picks = [
        Choice(kind="ingredient", id=jid(i), name=i.name, unit=i.unit)
        for i in [root --> [?:Ingredient]]
    ];
    picks += [
        Choice(kind="recipe", id=jid(r), name=r.name, unit="serving")
        for r in [root --> [?:Recipe]]
    ];
    return sorted(picks, key=lambda (c: Choice) -> str { c.name.lower() });
}
