impl PathFinder.step with Recipe entry {
    me = jid(here);
    self.names[me] = here.name;
    if me == self.goal {
        self.found = True;
        disengage;
    }
    fresh: list[Recipe] = [];
    for nxt in [here ->:UsesRecipe:->] {
        k = jid(nxt);
        if k not in self.parent {
            self.parent[k] = me;
            fresh.append(nxt);
        }
    }
    visit fresh;
}

impl UsedIn.step with Recipe entry {
    d = self.depth.get(jid(here), 0);
    fresh: list[Recipe] = [];
    for up in [here <-:UsesRecipe:<-] {
        k = jid(up);
        if k not in self.depth {
            self.depth[k] = d + 1;
            self.order.append(up);
            fresh.append(up);
        }
    }
    visit fresh;
}

impl own_recipe(id: str) -> Recipe {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe is not in your cookbook.");
}

impl find_recipe(called: str) -> Recipe | None {
    key = called.strip().lower();
    for r in [root --> [?:Recipe]] {
        if r.name.lower() == key {
            return r;
        }
    }
    return None;
}

impl recipe_cost(r: Recipe, memo: dict[str, float]) -> float {
    k = jid(r);
    if k in memo {
        return memo[k];
    }
    memo[k] = 0.0;
    total = 0.0;
    for (e, ing) in zip([edge r ->:UsesIngredient:->], [r ->:UsesIngredient:->]) {
        total += e.qty * ing.price;
    }
    for (link, sub) in zip([edge r ->:UsesRecipe:->], [r ->:UsesRecipe:->]) {
        total += link.qty * recipe_cost(sub, memo) / max(sub.servings, 1);
    }
    memo[k] = total;
    return total;
}

impl deep_allergens(r: Recipe, memo: dict[str, dict[str, list[str]]]) -> dict[str, list[str]] {
    k = jid(r);
    if k in memo {
        return memo[k];
    }
    found: dict[str, list[str]] = {};
    memo[k] = found;
    for ing in [r ->:UsesIngredient:->] {
        for a in ing.allergens {
            if a not in found {
                found[a] = [ing.name];
            }
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        below = deep_allergens(sub, memo);
        for (a, path) in below.items() {
            if a not in found {
                found[a] = [sub.name] + path;
            }
        }
    }
    return found;
}

impl loop_through(user: Recipe, used: Recipe) -> list[str] {
    if jid(user) == jid(used) {
        return [user.name, user.name];
    }
    w = used spawn PathFinder(goal=jid(user), parent={jid(used): ""});
    if not w.found {
        return [];
    }
    chain: list[str] = [];
    at = jid(user);
    while at != "" {
        chain.insert(0, w.names[at]);
        at = w.parent[at];
    }
    return [user.name] + chain;
}

impl checked_qty(qty: float) -> float {
    if qty <= 0 {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    if qty > 1000000 {
        raise RemoteRejected(detail="That quantity is too large.");
    }
    return qty;
}

impl checked_servings(servings: int) -> int {
    if servings < 1 or servings > 1000 {
        raise RemoteRejected(detail="Servings must be a whole number from 1 to 1000.");
    }
    return servings;
}

impl summary_of(r: Recipe) -> RecipeSummary {
    total = recipe_cost(r, {});
    found = deep_allergens(r, {});
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=total / max(r.servings, 1),
        allergens=[a for a in ALLERGENS if a in found],
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
    );
}

impl used_in_of(r: Recipe) -> list[RecipeRef] {
    w = r spawn UsedIn(depth={jid(r): 0});
    refs = [RecipeRef(id=jid(u), name=u.name, direct=w.depth[jid(u)] == 1) for u in w.order];
    return sorted(
        refs, key=lambda (x: RecipeRef) -> str { ("0" if x.direct else "1") + x.name.lower() }
    );
}

impl detail_of(r: Recipe) -> RecipeDetail {
    costs: dict[str, float] = {};
    total = recipe_cost(r, costs);
    lines: list[UseLine] = [];
    for (e, ing) in zip([edge r ->:UsesIngredient:->], [r ->:UsesIngredient:->]) {
        lines.append(
            UseLine(
                kind="ingredient",
                id=jid(ing),
                name=ing.name,
                qty=e.qty,
                unit=ing.unit,
                cost=e.qty * ing.price,
                allergens=list(ing.allergens),
            ),
        );
    }
    memo: dict[str, dict[str, list[str]]] = {};
    for (link, sub) in zip([edge r ->:UsesRecipe:->], [r ->:UsesRecipe:->]) {
        below = deep_allergens(sub, memo);
        lines.append(
            UseLine(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                qty=link.qty,
                unit="serving" if link.qty == 1 else "servings",
                cost=link.qty * recipe_cost(sub, costs) / max(sub.servings, 1),
                allergens=[a for a in ALLERGENS if a in below],
            ),
        );
    }
    sources: list[AllergenSource] = [];
    for a in ALLERGENS {
        direct = [ing.name for ing in [r ->:UsesIngredient:->] if a in ing.allergens];
        via: list[ViaRecipe] = [];
        for sub in [r ->:UsesRecipe:->] {
            below = deep_allergens(sub, memo);
            if a in below {
                via.append(
                    ViaRecipe(id=jid(sub), name=sub.name, path=" → ".join([sub.name] + below[a]))
                );
            }
        }
        if len(direct) > 0 or len(via) > 0 {
            sources.append(AllergenSource(allergen=a, ingredients=direct, recipes=via));
        }
    }
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=lines,
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=sources,
        used_in=used_in_of(r),
    );
}

impl list_recipes -> list[RecipeSummary] {
    found = [summary_of(r) for r in [root --> [?:Recipe]]];
    return sorted(found, key=lambda (x: RecipeSummary) -> str { x.name.lower() });
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary {
    clean = checked_name(name, "recipe");
    count = checked_servings(servings);
    if find_recipe(clean) is not None {
        raise RemoteRejected(detail=f"You already have a recipe called {clean}.");
    }
    kept = [s.strip() for s in steps if s.strip() != ""];
    made = root ++> Recipe(name=clean, servings=count, steps=kept);
    return summary_of(made);
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = own_recipe(id);
    clean = checked_name(name, "recipe");
    count = checked_servings(servings);
    other = find_recipe(clean);
    if other is not None and jid(other) != id {
        raise RemoteRejected(detail=f"You already have a recipe called {clean}.");
    }
    r.name = clean;
    r.servings = count;
    r.steps = [s.strip() for s in steps if s.strip() != ""];
    return detail_of(r);
}

impl delete_recipe(id: str) -> bool {
    r = own_recipe(id);
    users = [u.name for u in [r <-:UsesRecipe:<-]];
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{r.name} is used in {', '.join(users)}. Remove it from there first."
        );
    }
    del r;
    return True;
}

impl recipe_detail(id: str) -> RecipeDetail {
    return detail_of(own_recipe(id));
}

impl use_options -> list[UseOption] {
    opts = [
        UseOption(kind="ingredient", id=jid(i), name=i.name, unit=i.unit)
        for i in [root --> [?:Ingredient]]
    ];
    opts = opts + [
        UseOption(kind="recipe", id=jid(r), name=r.name, unit="servings")
        for r in [root --> [?:Recipe]]
    ];
    return sorted(opts, key=lambda (x: UseOption) -> str { x.name.lower() });
}

impl set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail {
    r = own_recipe(recipe_id);
    amount = checked_qty(qty);
    if kind == "ingredient" {
        ing = own_ingredient(target_id);
        edges = [edge r ->:UsesIngredient:-> ing];
        if len(edges) > 0 {
            edges[0].qty = amount;
        } else {
            r +>:UsesIngredient(qty=amount):+> ing;
        }
    } elif kind == "recipe" {
        sub = own_recipe(target_id);
        loop = loop_through(r, sub);
        if len(loop) > 0 {
            if len(loop) == 2 {
                raise RemoteRejected(detail=f"{r.name} can't use itself.");
            }
            raise RemoteRejected(
                detail=f"{r.name} can't use {sub.name}: {sub.name} already contains {r.name}, so "
                    f"they would form the loop {' → '.join(loop)}.",
            );
        }
        links = [edge r ->:UsesRecipe:-> sub];
        if len(links) > 0 {
            links[0].qty = amount;
        } else {
            r +>:UsesRecipe(qty=amount):+> sub;
        }
    } else {
        raise RemoteRejected(detail="A recipe uses an ingredient or another recipe.");
    }
    return detail_of(r);
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail {
    r = own_recipe(recipe_id);
    if kind == "ingredient" {
        ing = own_ingredient(target_id);
        r del ->:UsesIngredient:-> ing;
    } else {
        sub = own_recipe(target_id);
        r del ->:UsesRecipe:-> sub;
    }
    return detail_of(r);
}

impl delete_ingredient(id: str) -> bool {
    i = own_ingredient(id);
    users = [u.name for u in [i <-:UsesIngredient:<-]];
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{i.name} is used in {', '.join(users)}. Remove it from those recipes first."
        );
    }
    del i;
    return True;
}
