impl UsedIn.climb with Recipe entry {
    here_id = jid(here);
    level = self.depth.get(here_id, 0);
    for parent in [here <-:UsesRecipe:<-] {
        pid = jid(parent);
        if pid not in self.depth {
            self.depth[pid] = level + 1;
            self.order.append(parent);
            visit parent;
        }
    }
}

impl recipe_named(name: str) -> Recipe | None {
    wanted = name.lower();
    for r in my_recipes() {
        if r.name.lower() == wanted {
            return r;
        }
    }
    return None;
}

impl clean_servings(servings: int) -> int {
    if servings < 1 or servings > 1000 {
        raise RemoteRejected(detail="Servings is a whole number from 1 to 1000.");
    }
    return servings;
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl total_cost(r: Recipe) -> float {
    total = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        total += e.qty * i.price;
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [link -->][0];
        total += link.qty * total_cost(sub) / sub.servings;
    }
    return total;
}

impl allergens_of(r: Recipe) -> list[str] {
    found: set[str] = set();
    for i in [r ->:UsesIngredient:->] {
        found.update(i.allergens);
    }
    for sub in [r ->:UsesRecipe:->] {
        found.update(allergens_of(sub));
    }
    return [a for a in ALLERGENS if a in found];
}

impl chains(r: Recipe, allergen: str) -> list[list[str]] {
    out: list[list[str]] = [];
    for i in [r ->:UsesIngredient:->] {
        if allergen in i.allergens {
            out.append([i.name]);
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        for c in chains(sub, allergen) {
            out.append([sub.name] + c);
        }
    }
    return out;
}

impl loop_path(start: Recipe, goal: Recipe) -> list[Recipe] {
    if start == goal {
        return [start];
    }
    for sub in [start ->:UsesRecipe:->] {
        rest = loop_path(sub, goal);
        if rest {
            return [start] + rest;
        }
    }
    return [];
}

impl used_in(r: Recipe) -> list[RecipeLink] {
    w = r spawn UsedIn();
    return [RecipeLink(id=jid(p), name=p.name, depth=w.depth[jid(p)]) for p in w.order];
}

impl summary(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        per_serving=total_cost(r) / r.servings,
        allergens=allergens_of(r),
        used_in=len(used_in(r)),
    );
}

impl detail(r: Recipe) -> RecipeDetail {
    uses: list[UseView] = [];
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
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [link -->][0];
        uses.append(
            UseView(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                qty=link.qty,
                unit="servings",
                cost=link.qty * total_cost(sub) / sub.servings,
                allergens=allergens_of(sub),
            ),
        );
    }
    found: list[AllergenView] = [];
    for a in allergens_of(r) {
        direct = [i.name for i in [r ->:UsesIngredient:->] if a in i.allergens];
        via = [sub.name for sub in [r ->:UsesRecipe:->] if a in allergens_of(sub)];
        paths = [" → ".join(c) for c in chains(r, a) if len(c) > 1];
        found.append(AllergenView(allergen=a, direct=direct, via=via, paths=paths[:20]));
    }
    total = total_cost(r);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        total=total,
        per_serving=total / r.servings,
        allergens=found,
        used_in=used_in(r),
    );
}

impl add_recipe(name: str, servings: int, steps: list[str]) -> Recipe {
    text = clean_name(name, "recipe");
    if recipe_named(text) is not None {
        raise RemoteRejected(detail=f"You already have a recipe called {text}.");
    }
    return root ++> Recipe(name=text, servings=clean_servings(servings), steps=clean_steps(steps));
}

impl use_ingredient(r: Recipe, i: Ingredient, qty: float) {
    for e in [edge r ->:UsesIngredient:-> i] {
        e.qty = qty;
        return;
    }
    r +>:UsesIngredient(qty=qty):+> i;
}

impl use_recipe(r: Recipe, sub: Recipe, qty: float) {
    if sub == r {
        raise RemoteRejected(detail=f"A recipe can't use itself: {r.name} → {r.name}.");
    }
    path = loop_path(sub, r);
    if path {
        names = " → ".join([r.name] + [p.name for p in path]);
        raise RemoteRejected(detail=f"That would make a loop: {names}.");
    }
    for e in [edge r ->:UsesRecipe:-> sub] {
        e.qty = qty;
        return;
    }
    r +>:UsesRecipe(qty=qty):+> sub;
}

impl list_recipes -> list[RecipeSummary] {
    found = sorted(my_recipes(), key=lambda (r: Recipe) -> str { r.name.lower() });
    return [summary(r) for r in found];
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary {
    return summary(add_recipe(name, servings, steps));
}

impl recipe_detail(id: str) -> RecipeDetail {
    return detail(find_recipe(id));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = find_recipe(id);
    text = clean_name(name, "recipe");
    same = recipe_named(text);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"You already have a recipe called {text}.");
    }
    r.name = text;
    r.servings = clean_servings(servings);
    r.steps = clean_steps(steps);
    return detail(r);
}

impl delete_recipe(id: str) -> bool {
    r = find_recipe(id);
    users = [p.name for p in [r <-:UsesRecipe:<-]];
    if users {
        raise RemoteRejected(
            detail=f"{r.name} is used in {', '.join(users)}. Take it out of those recipes first."
        );
    }
    for p in [r <-:Cooks:<-] {
        del p;
    }
    del r;
    return True;
}

impl set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail {
    r = find_recipe(recipe_id);
    if qty <= 0 or qty > 1000000 {
        raise RemoteRejected(detail="Give a quantity above zero.");
    }
    if kind == "ingredient" {
        use_ingredient(r, find_ingredient(target_id), qty);
    } elif kind == "recipe" {
        use_recipe(r, find_recipe(target_id), qty);
    } else {
        raise RemoteRejected(detail="A recipe uses an ingredient or another recipe.");
    }
    return detail(r);
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail {
    r = find_recipe(recipe_id);
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        r del ->:UsesIngredient:-> i;
    } else {
        sub = find_recipe(target_id);
        r del ->:UsesRecipe:-> sub;
    }
    return detail(r);
}
