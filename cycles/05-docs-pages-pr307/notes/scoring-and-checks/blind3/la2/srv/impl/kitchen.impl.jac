impl own_ingredient(id: str) -> Ingredient | None {
    n = jobj(id);
    if isinstance(n, Ingredient) and n in [root --> [?:Ingredient]] {
        return n;
    }
    return None;
}

impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=list(i.allergens),
        used_by=sorted([r.name for r in [i <-:UsesIngredient:<-]]),
    );
}

impl check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> str {
    if name.strip() == "" {
        return "Give the ingredient a name.";
    }
    if unit not in UNITS {
        return "The unit must be g, ml or piece.";
    }
    if price < 0 {
        return "The price can't be negative.";
    }
    for a in allergens {
        if a not in ALLERGENS {
            return f"'{a}' isn't one of the allergens Larder knows.";
        }
    }
    return "";
}

impl list_ingredients -> list[IngredientView] {
    found = [root --> [?:Ingredient]];
    return [
        ingredient_view(i)
        for i in sorted(found, key=lambda (i: Ingredient) -> str { i.name.lower() })
    ];
}

impl save_ingredient(id: str, name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    wrong = check_ingredient(name, unit, price, allergens);
    if wrong != "" {
        return Outcome(ok=False, error=wrong);
    }
    clean = name.strip();
    same = [
        i
        for i in [root --> [?:Ingredient]]
        if i.name.lower() == clean.lower() and jid(i) != id
    ];
    if same {
        return Outcome(ok=False, error=f"You already have an ingredient called '{same[0].name}'.");
    }
    kept = [a for a in ALLERGENS if a in allergens];
    if id == "" {
        made = root ++> Ingredient(name=clean, unit=unit, price=float(price), allergens=kept);
        return Outcome(ok=True, id=jid(made));
    }
    found = own_ingredient(id);
    if found is None {
        return Outcome(ok=False, error="That ingredient isn't in your larder.");
    }
    found.name = clean;
    found.unit = unit;
    found.price = float(price);
    found.allergens = kept;
    return Outcome(ok=True, id=id);
}

impl delete_ingredient(id: str) -> Outcome {
    found = own_ingredient(id);
    if found is None {
        return Outcome(ok=False, error="That ingredient isn't in your larder.");
    }
    del found;
    return Outcome(ok=True, id=id);
}

impl UsedIn.climb with Recipe entry {
    key = jid(here);
    if key in self.seen {
        return;
    }
    self.seen.add(key);
    if key != self.start {
        self.found.append(here);
    }
    visit [<-:UsesRecipe:<-];
}

impl own_recipe(id: str) -> Recipe | None {
    n = jobj(id);
    if isinstance(n, Recipe) and n in [root --> [?:Recipe]] {
        return n;
    }
    return None;
}

impl needs(r: Recipe, servings: float, into: dict[str, Need], depth: int = 0) {
    if depth > 64 or r.servings <= 0 {
        return;
    }
    factor = servings / r.servings;
    for e in [edge r ->:UsesIngredient:->] {
        ing = [e -->][0];
        key = jid(ing);
        if key in into {
            into[key].qty += e.qty * factor;
        } else {
            into[key] = Need(ingredient=ing, qty=e.qty * factor);
        }
    }
    for link in [edge r ->:UsesRecipe:->] {
        needs([link -->][0], link.qty * factor, into, depth + 1);
    }
}

impl cost_of(r: Recipe, servings: float) -> float {
    into: dict[str, Need] = {};
    needs(r, servings, into);
    return sum([n.qty * n.ingredient.price for n in into.values()]);
}

impl allergen_trails(r: Recipe, trail: list[str], out: dict[str, list[list[str]]], depth: int = 0) {
    if depth > 64 {
        return;
    }
    for ing in [r ->:UsesIngredient:->] {
        for a in ing.allergens {
            out[a] = out.get(a, []) + [trail + [ing.name]];
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        allergen_trails(sub, trail + [sub.name], out, depth + 1);
    }
}

impl allergens_of(r: Recipe) -> list[str] {
    out: dict[str, list[list[str]]] = {};
    allergen_trails(r, [], out);
    return [a for a in ALLERGENS if a in out];
}

impl path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe] {
    if start == goal {
        return [start];
    }
    key = jid(start);
    if key in seen {
        return [];
    }
    seen.add(key);
    for sub in [start ->:UsesRecipe:->] {
        rest = path_between(sub, goal, seen);
        if rest {
            return [start] + rest;
        }
    }
    return [];
}

impl users_of(r: Recipe) -> list[Recipe] {
    w = r spawn UsedIn(start=jid(r));
    return w.found;
}

impl summary_of(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=cost_of(r, 1.0),
        allergens=allergens_of(r),
        uses=len([r -->]),
    );
}

impl list_recipes -> list[RecipeSummary] {
    found = [root --> [?:Recipe]];
    return [summary_of(r) for r in sorted(found, key=lambda (r: Recipe) -> str { r.name.lower() })];
}

impl save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    clean = name.strip();
    if clean == "" {
        return Outcome(ok=False, error="Give the recipe a name.");
    }
    if servings < 1 {
        return Outcome(ok=False, error="A recipe makes at least 1 serving.");
    }
    same = [r for r in [root --> [?:Recipe]] if r.name.lower() == clean.lower() and jid(r) != id];
    if same {
        return Outcome(ok=False, error=f"You already have a recipe called '{same[0].name}'.");
    }
    kept = [s.strip() for s in steps if s.strip() != ""];
    if id == "" {
        made = root ++> Recipe(name=clean, servings=servings, steps=kept);
        return Outcome(ok=True, id=jid(made));
    }
    found = own_recipe(id);
    if found is None {
        return Outcome(ok=False, error="That recipe isn't yours.");
    }
    found.name = clean;
    found.servings = servings;
    found.steps = kept;
    return Outcome(ok=True, id=id);
}

impl delete_recipe(id: str) -> Outcome {
    found = own_recipe(id);
    if found is None {
        return Outcome(ok=False, error="That recipe isn't yours.");
    }
    users = [r.name for r in [found <-:UsesRecipe:<-]];
    if users {
        return Outcome(
            ok=False,
            error=f"{found.name} is used in {', '.join(users)}. Remove it from there first.",
        );
    }
    del found;
    return Outcome(ok=True, id=id);
}

impl get_recipe(id: str) -> RecipeDetail | None {
    r = own_recipe(id);
    if r is None {
        return None;
    }
    uses: list[UseView] = [];
    for e in [edge r ->:UsesIngredient:->] {
        ing = [e -->][0];
        uses.append(
            UseView(
                target_id=jid(ing),
                kind="ingredient",
                name=ing.name,
                qty=e.qty,
                unit=ing.unit,
                cost=e.qty * ing.price,
                allergens=[a for a in ALLERGENS if a in ing.allergens],
            ),
        );
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = [link -->][0];
        uses.append(
            UseView(
                target_id=jid(sub),
                kind="recipe",
                name=sub.name,
                qty=link.qty,
                unit="serving" if link.qty == 1 else "servings",
                cost=cost_of(sub, link.qty),
                allergens=allergens_of(sub),
            ),
        );
    }
    trails: dict[str, list[list[str]]] = {};
    allergen_trails(r, [], trails);
    sources: list[AllergenSource] = [];
    for a in ALLERGENS {
        if a not in trails {
            continue;
        }
        found = trails[a];
        via: list[str] = [];
        for t in found {
            if len(t) > 1 and t[0] not in via {
                via.append(t[0]);
            }
        }
        sources.append(
            AllergenSource(
                allergen=a,
                paths=[" › ".join(t) for t in found],
                via=via,
                direct=any([len(t) == 1 for t in found]),
            ),
        );
    }
    direct = [jid(u) for u in [r <-:UsesRecipe:<-]];
    used_in = [
        RecipeRef(id=jid(u), name=u.name, direct=jid(u) in direct)
        for u in sorted(users_of(r), key=lambda (u: Recipe) -> str { u.name.lower() })
    ];
    total = cost_of(r, float(r.servings));
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=sorted(uses, key=lambda (u: UseView) -> str { u.kind + u.name.lower() }),
        cost_total=total,
        cost_per_serving=total / r.servings,
        allergens=sources,
        used_in=used_in,
    );
}

impl add_use(recipe_id: str, target_id: str, qty: float) -> Outcome {
    r = own_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe isn't yours.");
    }
    if qty <= 0 {
        return Outcome(ok=False, error="The quantity must be more than 0.");
    }
    ing = own_ingredient(target_id);
    if ing is not None {
        existing = [edge r ->:UsesIngredient:-> ing];
        if existing {
            existing[0].qty = float(qty);
        } else {
            r +>:UsesIngredient(qty=float(qty)):+> ing;
        }
        return Outcome(ok=True, id=target_id);
    }
    sub = own_recipe(target_id);
    if sub is None {
        return Outcome(ok=False, error="Pick an ingredient or a recipe of yours.");
    }
    loop = path_between(sub, r, set());
    if loop {
        names = [r.name] + [x.name for x in loop];
        if sub == r {
            names = [r.name, r.name];
        }
        return Outcome(
            ok=False,
            error=f"{r.name} can't use {sub.name}: that would make a loop ({' → '.join(names)}).",
        );
    }
    existing_sub = [edge r ->:UsesRecipe:-> sub];
    if existing_sub {
        existing_sub[0].qty = float(qty);
    } else {
        r +>:UsesRecipe(qty=float(qty)):+> sub;
    }
    return Outcome(ok=True, id=target_id);
}

impl remove_use(recipe_id: str, target_id: str) -> Outcome {
    r = own_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe isn't yours.");
    }
    ing = own_ingredient(target_id);
    if ing is not None {
        r del ->:UsesIngredient:-> ing;
    }
    sub = own_recipe(target_id);
    if sub is not None {
        r del ->:UsesRecipe:-> sub;
    }
    return Outcome(ok=True, id=target_id);
}
