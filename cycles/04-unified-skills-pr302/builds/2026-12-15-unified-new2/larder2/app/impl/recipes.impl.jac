impl UsedIn.climb with Recipe entry {
    here_id = jid(here);
    d = self.depth.get(here_id, 0);
    if d > 0 {
        self.found.append(
            RecipeLink(id=here_id, name=here.name, depth=d, via=self.via.get(here_id, ""))
        );
    } else {
        self.depth[here_id] = 0;
    }
    fresh: list[Recipe] = [];
    for parent in [here <-:UsesRecipe:<-] {
        pid = jid(parent);
        if pid not in self.depth {
            self.depth[pid] = d + 1;
            self.via[pid] = here.name;
            fresh.append(parent);
        }
    }
    visit fresh;
}

impl find_recipe(id: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl recipe_named(called: str) -> Recipe | None {
    want = clean_name(called).lower();
    for r in [root --> [?:Recipe]] {
        if r.name.lower() == want {
            return r;
        }
    }
    return None;
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [" ".join(s.split()) for s in steps if s.strip() != ""];
}

impl check_recipe(name: str, servings: int, own_id: str) -> str {
    if clean_name(name) == "" {
        return "Give the recipe a name.";
    }
    if servings < 1 {
        return "A recipe makes at least 1 serving.";
    }
    same = recipe_named(name);
    if same is not None and jid(same) != own_id {
        return f"You already have a recipe called '{same.name}'.";
    }
    return "";
}

impl ingredient_quantity(r: Recipe, i: Ingredient) -> float {
    return sum([e.quantity for e in [edge r ->:UsesIngredient:-> i]]);
}

impl recipe_servings_used(r: Recipe, sub: Recipe) -> float {
    return sum([e.servings for e in [edge r ->:UsesRecipe:-> sub]]);
}

impl total_cost(r: Recipe, memo: dict[str, float], visiting: set[str]) -> float {
    rid = jid(r);
    if rid in memo {
        return memo[rid];
    }
    if rid in visiting {
        return 0.0;
    }
    visiting.add(rid);
    cost = 0.0;
    for i in [r ->:UsesIngredient:->] {
        cost += ingredient_quantity(r, i) * i.price;
    }
    for sub in [r ->:UsesRecipe:->] {
        cost += recipe_servings_used(r, sub)
            * total_cost(sub, memo, visiting)
            / max(sub.servings, 1);
    }
    visiting.remove(rid);
    memo[rid] = cost;
    return cost;
}

impl gather_allergens(
    r: Recipe, path: list[str], into: dict[str, list[AllergenSource]], visiting: set[str]
) {
    rid = jid(r);
    if rid in visiting {
        return;
    }
    visiting.add(rid);
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            known = into.get(a, []);
            if not any([s.ingredient == i.name and s.path == path for s in known]) {
                into[a] = known + [AllergenSource(ingredient=i.name, path=path)];
            }
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        gather_allergens(sub, path + [sub.name], into, visiting);
    }
    visiting.remove(rid);
}

impl allergens_of(r: Recipe) -> list[AllergenView] {
    into: dict[str, list[AllergenSource]] = {};
    gather_allergens(r, [], into, set());
    return [AllergenView(allergen=a, sources=into[a]) for a in ALLERGENS if a in into];
}

impl loop_path(start: Recipe, goal: Recipe, seen: set[str]) -> list[str] {
    if jid(start) == jid(goal) {
        return [start.name];
    }
    seen.add(jid(start));
    for sub in [start ->:UsesRecipe:->] {
        if jid(sub) not in seen {
            rest = loop_path(sub, goal, seen);
            if len(rest) > 0 {
                return [start.name] + rest;
            }
        }
    }
    return [];
}

impl summary(r: Recipe, memo: dict[str, float]) -> RecipeSummary {
    cost = total_cost(r, memo, set());
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=cost / max(r.servings, 1),
        allergens=[a.allergen for a in allergens_of(r)],
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
    );
}

impl list_recipes -> list[RecipeSummary] {
    memo: dict[str, float] = {};
    found = [summary(r, memo) for r in [root --> [?:Recipe]]];
    return sorted(found, key=lambda (s: RecipeSummary) -> str { s.name.lower() });
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> Outcome {
    why = check_recipe(name, servings, "");
    if why != "" {
        return refused(why);
    }
    made = root ++> Recipe(name=clean_name(name), servings=servings, steps=clean_steps(steps));
    return done(jid(made));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    r = find_recipe(id);
    if r is None {
        return refused("That recipe is not one of yours.");
    }
    why = check_recipe(name, servings, id);
    if why != "" {
        return refused(why);
    }
    r.name = clean_name(name);
    r.servings = servings;
    r.steps = clean_steps(steps);
    return done(id);
}

impl delete_recipe(id: str) -> Outcome {
    r = find_recipe(id);
    if r is None {
        return refused("That recipe is not one of yours.");
    }
    users = sorted([p.name for p in [r <-:UsesRecipe:<-]]);
    if len(users) > 0 {
        return refused(
            f"{r.name} is used by {', '.join(users)}. Take it out of those recipes first."
        );
    }
    for planned in [r <-:Planned:<-] {
        remove(planned);
    }
    remove(r);
    return done(id);
}

impl set_use(recipe_id: str, kind: str, target_id: str, quantity: float) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return refused("That recipe is not one of yours.");
    }
    if not (quantity > 0.0) {
        return refused("The quantity must be more than 0.");
    }
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        if i is None {
            return refused("That ingredient is not in your larder.");
        }
        r del ->:UsesIngredient:-> i;
        r +>:UsesIngredient(quantity=quantity):+> i;
        return done(target_id);
    }
    if kind == "recipe" {
        sub = find_recipe(target_id);
        if sub is None {
            return refused("That recipe is not one of yours.");
        }
        if jid(sub) == jid(r) {
            return refused(f"A recipe can't use itself: {r.name} → {r.name}.");
        }
        back = loop_path(sub, r, set());
        if len(back) > 0 {
            names = [r.name] + back;
            return refused(
                f"That would make a loop: {' → '.join(names)}. A recipe can't contain itself."
            );
        }
        r del ->:UsesRecipe:-> sub;
        r +>:UsesRecipe(servings=quantity):+> sub;
        return done(target_id);
    }
    return refused("A recipe uses an ingredient or another recipe.");
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return refused("That recipe is not one of yours.");
    }
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        if i is not None {
            r del ->:UsesIngredient:-> i;
        }
    } elif kind == "recipe" {
        sub = find_recipe(target_id);
        if sub is not None {
            r del ->:UsesRecipe:-> sub;
        }
    }
    return done(target_id);
}

impl recipe_detail(id: str) -> RecipeDetail | None {
    r = find_recipe(id);
    if r is None {
        return None;
    }
    memo: dict[str, float] = {};
    uses: list[UseView] = [];
    for i in [r ->:UsesIngredient:->] {
        q = ingredient_quantity(r, i);
        uses.append(
            UseView(
                kind="ingredient",
                id=jid(i),
                name=i.name,
                quantity=q,
                unit=i.unit,
                cost=q * i.price,
                allergens=[a for a in ALLERGENS if a in i.allergens],
            ),
        );
    }
    for sub in [r ->:UsesRecipe:->] {
        q = recipe_servings_used(r, sub);
        uses.append(
            UseView(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                quantity=q,
                unit="serving" if q == 1.0 else "servings",
                cost=q * total_cost(sub, memo, set()) / max(sub.servings, 1),
                allergens=[a.allergen for a in allergens_of(sub)],
            ),
        );
    }
    cost = total_cost(r, memo, set());
    walk = r spawn UsedIn();
    return RecipeDetail(
        id=id,
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        total_cost=cost,
        cost_per_serving=cost / max(r.servings, 1),
        allergens=allergens_of(r),
        used_in=sorted(walk.found, key=lambda (l: RecipeLink) -> int { l.depth }),
    );
}
