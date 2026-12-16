impl own_ingredient(id: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl ingredient_row(i: Ingredient) -> IngredientRow {
    return IngredientRow(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=i.allergens,
        used_in=len([i <-:UsesIngredient:<-]),
    );
}

impl clean_allergens(given: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in given];
}

impl ingredients -> list[IngredientRow] {
    found = sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
    return [ingredient_row(i) for i in found];
}

impl save_ingredient(id: str, name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    called = name.strip();
    if called == "" {
        return Outcome(ok=False, message="Give the ingredient a name.");
    }
    if unit not in UNITS {
        return Outcome(ok=False, message="The unit must be g, ml or piece.");
    }
    if price < 0 {
        return Outcome(ok=False, message="The price can't be negative.");
    }
    for other in [root --> [?:Ingredient]] {
        if other.name.lower() == called.lower() and jid(other) != id {
            return Outcome(
                ok=False, message=f"You already have an ingredient called {other.name}."
            );
        }
    }
    if id == "" {
        made = root ++> Ingredient(
            name=called, unit=unit, price=price, allergens=clean_allergens(allergens)
        );
        return Outcome(ok=True, message=f"Added {called}.", id=jid(made));
    }
    found = own_ingredient(id);
    if found is None {
        return Outcome(ok=False, message="That ingredient isn't in your larder.");
    }
    found.name = called;
    found.unit = unit;
    found.price = price;
    found.allergens = clean_allergens(allergens);
    return Outcome(ok=True, message=f"Saved {called}.", id=id);
}

impl delete_ingredient(id: str) -> Outcome {
    found = own_ingredient(id);
    if found is None {
        return Outcome(ok=False, message="That ingredient isn't in your larder.");
    }
    users = [r.name for r in [found <-:UsesIngredient:<-]];
    if len(users) > 0 {
        return Outcome(
            ok=False,
            message=f"{found.name} is used in {', '.join(users)}. Take it out of those recipes "
                f"first.",
        );
    }
    remove(found);
    return Outcome(ok=True, message=f"Removed {found.name}.");
}

impl LoopFinder.step with Recipe entry {
    self.names[jid(here)] = here.name;
    if jid(here) == self.goal {
        self.found = True;
        disengage;
    }
    fresh: list[Recipe] = [];
    for nxt in [here ->:UsesRecipe:->] {
        k = jid(nxt);
        if k not in self.came_from {
            self.came_from[k] = jid(here);
            fresh.append(nxt);
        }
    }
    visit fresh;
}

impl UsedInFinder.step with Recipe entry {
    k = jid(here);
    d = self.depth.get(k, 0);
    if d > 0 {
        self.found.append(UsedInRow(id=k, name=here.name, depth=d, via=self.via.get(k, [])));
    }
    fresh: list[Recipe] = [];
    for parent in [here <-:UsesRecipe:<-] {
        p = jid(parent);
        if p not in self.depth {
            self.depth[p] = d + 1;
            self.via[p] = ([here.name] + self.via.get(k, [])) if d > 0 else [];
            fresh.append(parent);
        }
    }
    visit fresh;
}

impl own_recipe(id: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl loop_through(r: Recipe, sub: Recipe) -> list[str] {
    if jid(r) == jid(sub) {
        return [r.name, r.name];
    }
    w = sub spawn LoopFinder(goal=jid(r), came_from={jid(sub): ""});
    if not w.found {
        return [];
    }
    path: list[str] = [];
    k = jid(r);
    while k != "" {
        path.insert(0, w.names[k]);
        k = w.came_from[k];
    }
    return [r.name] + path;
}

impl batch_cost(r: Recipe, memo: dict[str, float]) -> float {
    k = jid(r);
    if k in memo {
        return memo[k];
    }
    total = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        total += e.qty * [e -->][0].price;
    }
    for se in [edge r ->:UsesRecipe:->] {
        total += se.qty * serving_cost([se -->][0], memo);
    }
    memo[k] = total;
    return total;
}

impl serving_cost(r: Recipe, memo: dict[str, float]) -> float {
    return batch_cost(r, memo) / max(r.servings, 1);
}

impl allergen_map(r: Recipe, memo: dict[str, dict[str, list[str]]]) -> dict[str, list[str]] {
    k = jid(r);
    if k in memo {
        return memo[k];
    }
    found: dict[str, list[str]] = {};
    for ing in [r ->:UsesIngredient:->] {
        for a in ing.allergens {
            have = found.get(a, []);
            if ing.name not in have {
                found[a] = have + [ing.name];
            }
        }
    }
    for kid in [r ->:UsesRecipe:->] {
        for (a, names) in allergen_map(kid, memo).items() {
            have = found.get(a, []);
            found[a] = have + [n for n in names if n not in have];
        }
    }
    memo[k] = found;
    return found;
}

impl recipe_row(
    r: Recipe, costs: dict[str, float], seen: dict[str, dict[str, list[str]]]
) -> RecipeRow {
    deep = allergen_map(r, seen);
    return RecipeRow(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r, costs),
        allergens=[a for a in ALLERGENS if a in deep],
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
        used_in=len([r <-:UsesRecipe:<-]),
    );
}

impl find_use(r: Recipe, use_id: str) -> UsesIngredient | UsesRecipe | None {
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            return e;
        }
    }
    for se in [edge r ->:UsesRecipe:->] {
        if jid(se) == use_id {
            return se;
        }
    }
    return None;
}

impl recipes -> list[RecipeRow] {
    costs: dict[str, float] = {};
    seen: dict[str, dict[str, list[str]]] = {};
    found = sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
    return [recipe_row(r, costs, seen) for r in found];
}

impl recipe(id: str) -> RecipeDetail | None {
    r = own_recipe(id);
    if r is None {
        return None;
    }
    costs: dict[str, float] = {};
    seen: dict[str, dict[str, list[str]]] = {};
    uses: list[UseRow] = [];
    for e in [edge r ->:UsesIngredient:->] {
        ing = [e -->][0];
        uses.append(
            UseRow(
                id=jid(e),
                kind="ingredient",
                target=jid(ing),
                name=ing.name,
                qty=e.qty,
                unit=ing.unit,
                line_cost=e.qty * ing.price,
            ),
        );
    }
    for se in [edge r ->:UsesRecipe:->] {
        made_of = [se -->][0];
        uses.append(
            UseRow(
                id=jid(se),
                kind="recipe",
                target=jid(made_of),
                name=made_of.name,
                qty=se.qty,
                unit="servings",
                line_cost=se.qty * serving_cost(made_of, costs),
            ),
        );
    }
    infos: list[AllergenInfo] = [];
    for a in ALLERGENS {
        sources: list[Source] = [];
        for ing in [r ->:UsesIngredient:->] {
            if a in ing.allergens {
                sources.append(
                    Source(kind="ingredient", id=jid(ing), name=ing.name, ingredients=[ing.name])
                );
            }
        }
        for kid in [r ->:UsesRecipe:->] {
            deep = allergen_map(kid, seen);
            if a in deep {
                sources.append(
                    Source(kind="recipe", id=jid(kid), name=kid.name, ingredients=deep[a])
                );
            }
        }
        if len(sources) > 0 {
            infos.append(AllergenInfo(allergen=a, sources=sources));
        }
    }
    w = r spawn UsedInFinder(depth={jid(r): 0});
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        batch_cost=batch_cost(r, costs),
        cost_per_serving=serving_cost(r, costs),
        allergens=infos,
        used_in=sorted(w.found, key=lambda (u: UsedInRow) -> int { u.depth }),
    );
}

impl save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    called = name.strip();
    if called == "" {
        return Outcome(ok=False, message="Give the recipe a name.");
    }
    if servings < 1 {
        return Outcome(ok=False, message="A recipe makes at least 1 serving.");
    }
    for other in [root --> [?:Recipe]] {
        if other.name.lower() == called.lower() and jid(other) != id {
            return Outcome(ok=False, message=f"You already have a recipe called {other.name}.");
        }
    }
    kept = [s.strip() for s in steps if s.strip() != ""];
    if id == "" {
        made = root ++> Recipe(name=called, servings=servings, steps=kept);
        return Outcome(ok=True, message=f"Created {called}.", id=jid(made));
    }
    r = own_recipe(id);
    if r is None {
        return Outcome(ok=False, message="That recipe isn't yours.");
    }
    r.name = called;
    r.servings = servings;
    r.steps = kept;
    return Outcome(ok=True, message=f"Saved {called}.", id=id);
}

impl delete_recipe(id: str) -> Outcome {
    r = own_recipe(id);
    if r is None {
        return Outcome(ok=False, message="That recipe isn't yours.");
    }
    parents = [p.name for p in [r <-:UsesRecipe:<-]];
    if len(parents) > 0 {
        return Outcome(
            ok=False,
            message=f"{r.name} is used in {', '.join(parents)}. Take it out of those first.",
        );
    }
    remove(r);
    return Outcome(ok=True, message=f"Deleted {r.name}.");
}

impl add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome {
    r = own_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, message="That recipe isn't yours.");
    }
    if qty <= 0 {
        return Outcome(ok=False, message="The quantity must be more than 0.");
    }
    if kind == "ingredient" {
        ing = own_ingredient(target_id);
        if ing is None {
            return Outcome(ok=False, message="That ingredient isn't in your larder.");
        }
        for e in [edge r ->:UsesIngredient:->] {
            if [e -->][0] == ing {
                e.qty = qty;
                return Outcome(
                    ok=True, message=f"{ing.name} is now {qty:g} {ing.unit}.", id=jid(e)
                );
            }
        }
        r +>:UsesIngredient(qty=qty):+> ing;
        return Outcome(ok=True, message=f"Added {qty:g} {ing.unit} of {ing.name}.");
    }
    if kind != "recipe" {
        return Outcome(ok=False, message="A recipe uses an ingredient or another recipe.");
    }
    sub = own_recipe(target_id);
    if sub is None {
        return Outcome(ok=False, message="That recipe isn't yours.");
    }
    loop = loop_through(r, sub);
    if len(loop) > 0 {
        if jid(r) == jid(sub) {
            return Outcome(ok=False, message=f"{r.name} can't use itself.");
        }
        return Outcome(
            ok=False,
            message=f"{r.name} can't use {sub.name}: {sub.name} already uses {r.name}, so they "
                f"would form a loop: {' → '.join(loop)}.",
        );
    }
    for se in [edge r ->:UsesRecipe:->] {
        if [se -->][0] == sub {
            se.qty = qty;
            return Outcome(ok=True, message=f"{sub.name} is now {qty:g} servings.", id=jid(se));
        }
    }
    r +>:UsesRecipe(qty=qty):+> sub;
    return Outcome(ok=True, message=f"Added {qty:g} servings of {sub.name}.");
}

impl update_use(recipe_id: str, use_id: str, qty: float) -> Outcome {
    r = own_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, message="That recipe isn't yours.");
    }
    if qty <= 0 {
        return Outcome(ok=False, message="The quantity must be more than 0.");
    }
    e = find_use(r, use_id);
    if e is None {
        return Outcome(ok=False, message="That item isn't in this recipe.");
    }
    e.qty = qty;
    return Outcome(ok=True, message="Quantity saved.");
}

impl remove_use(recipe_id: str, use_id: str) -> Outcome {
    r = own_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, message="That recipe isn't yours.");
    }
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            gone = [e -->][0].name;
            del e;
            return Outcome(ok=True, message=f"Took {gone} out of {r.name}.");
        }
    }
    for se in [edge r ->:UsesRecipe:->] {
        if jid(se) == use_id {
            gone = [se -->][0].name;
            del se;
            return Outcome(ok=True, message=f"Took {gone} out of {r.name}.");
        }
    }
    return Outcome(ok=False, message="That item isn't in this recipe.");
}

impl IngredientGatherer.gather with Recipe entry {
    self.seen.add(jid(here));
    for ing in [here ->:UsesIngredient:->] {
        if ing.name not in self.names {
            self.names.append(ing.name);
        }
    }
    visit [kid for kid in [here ->:UsesRecipe:->] if jid(kid) not in self.seen];
}

impl every_ingredient(r: Recipe) -> list[str] {
    return (r spawn IngredientGatherer()).names;
}
