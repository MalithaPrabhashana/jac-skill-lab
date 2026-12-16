impl ingredients -> list[Ingredient] {
    return sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
}

impl find_ingredient(id: str) -> Ingredient {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    raise RemoteRejected(detail="That ingredient is not in your larder.");
}

impl ingredient_named(called: str) -> Ingredient | None {
    wanted = called.strip().lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.strip().lower() == wanted {
            return i;
        }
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
        used_in=sorted([r.name for r in [i <-:Needs:<-]]),
    );
}

impl clean_allergens(given: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in given];
}

impl check_ingredient(name: str, unit: str, price: float) {
    if name.strip() == "" {
        raise RemoteRejected(detail="Give the ingredient a name.");
    }
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit must be g, ml or piece.");
    }
    if price < 0 {
        raise RemoteRejected(detail="A price can't be negative.");
    }
}

impl list_ingredients -> list[IngredientView] {
    return [ingredient_view(i) for i in ingredients()];
}

impl save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView {
    check_ingredient(name, unit, price);
    same = ingredient_named(name);
    if id == "" {
        if same is not None {
            raise RemoteRejected(detail=f"{same.name} is already in your larder.");
        }
        made = root ++> Ingredient(
            name=name.strip(), unit=unit, price=price, allergens=clean_allergens(allergens)
        );
        return ingredient_view(made);
    }
    i = find_ingredient(id);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"{same.name} is already in your larder.");
    }
    i.name = name.strip();
    i.unit = unit;
    i.price = price;
    i.allergens = clean_allergens(allergens);
    return ingredient_view(i);
}

impl delete_ingredient(id: str) -> bool {
    i = find_ingredient(id);
    users = sorted([r.name for r in [i <-:Needs:<-]]);
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{i.name} is used in {', '.join(users)}. Take it out of those recipes first."
        );
    }
    remove(i);
    return True;
}

impl Rollup.descend with Recipe entry {
    visit [->:Includes:->];
}

impl Rollup.total with Recipe exit {
    key = jid(here);
    if key in self.cost {
        return;
    }
    total = 0.0;
    needs: dict[str, float] = {};
    traces: dict[str, list[str]] = {};
    for i in [here ->:Needs:->] {
        qty = [edge here ->:Needs:-> i][0].qty;
        total += qty * i.price;
        needs[jid(i)] = needs.get(jid(i), 0.0) + qty;
        for a in i.allergens {
            traces[a] = traces.get(a, []) + [i.name];
        }
    }
    for sub in [here ->:Includes:->] {
        sk = jid(sub);
        share = [edge here ->:Includes:-> sub][0].servings / max(sub.servings, 1);
        total += share * self.cost[sk];
        for (ik, q) in self.needs[sk].items() {
            needs[ik] = needs.get(ik, 0.0) + q * share;
        }
        for (a, paths) in self.traces[sk].items() {
            traces[a] = traces.get(a, []) + [f"{sub.name} › {p}" for p in paths];
        }
    }
    self.cost[key] = total;
    self.needs[key] = needs;
    self.traces[key] = traces;
}

impl PathTo.step with Recipe entry {
    key = jid(here);
    self.names[key] = here.name;
    if key == self.goal {
        self.found = True;
        disengage;
    }
    if key in self.seen {
        return;
    }
    self.seen.add(key);
    for kid in [here ->:Includes:->] {
        if jid(kid) not in self.came_from {
            self.came_from[jid(kid)] = key;
        }
    }
    visit [->:Includes:->];
}

impl UsedIn.climb with Recipe entry {
    key = jid(here);
    if key in self.seen {
        return;
    }
    if len(self.seen) > 0 {
        self.found.append(here);
    }
    self.seen.add(key);
    for parent in [here <-:Includes:<-] {
        if jid(parent) not in self.via {
            self.via[jid(parent)] = key;
        }
    }
    visit [<-:Includes:<-];
}

impl recipes -> list[Recipe] {
    return sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
}

impl find_recipe(id: str) -> Recipe {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe is not one of yours.");
}

impl recipe_named(called: str) -> Recipe | None {
    wanted = called.strip().lower();
    for r in [root --> [?:Recipe]] {
        if r.name.strip().lower() == wanted {
            return r;
        }
    }
    return None;
}

impl rollup(r: Recipe) -> Rollup {
    return r spawn Rollup();
}

impl loop_through(user: Recipe, used: Recipe) -> list[str] {
    if jid(user) == jid(used) {
        return [user.name, user.name];
    }
    w = used spawn PathTo(goal=jid(user));
    if not w.found {
        return [];
    }
    chain: list[str] = [];
    k = jid(user);
    while k != jid(used) {
        chain = [w.names[k]] + chain;
        k = w.came_from[k];
    }
    return [user.name, used.name] + chain;
}

impl used_in(r: Recipe) -> list[UsedInView] {
    w = r spawn UsedIn();
    names: dict[str, str] = {jid(r): r.name};
    for u in w.found {
        names[jid(u)] = u.name;
    }
    seen = [
        UsedInView(
            id=jid(u), name=u.name, through="" if w.via[jid(u)] == jid(r) else names[w.via[jid(u)]]
        )
        for u in w.found
    ];
    return sorted(
        seen, key=lambda (v: UsedInView) -> str { ("1" if v.through else "0") + v.name.lower() }
    );
}

impl recipe_summary(r: Recipe, totals: Rollup) -> RecipeSummary {
    key = jid(r);
    return RecipeSummary(
        id=key,
        name=r.name,
        servings=r.servings,
        cost_per_serving=totals.cost[key] / max(r.servings, 1),
        allergens=[a for a in ALLERGENS if a in totals.traces[key]],
        uses=len([r ->:Needs:->]) + len([r ->:Includes:->]),
    );
}

impl recipe_view(r: Recipe) -> RecipeView {
    totals = rollup(r);
    key = jid(r);
    uses: list[UseView] = [];
    for i in [r ->:Needs:->] {
        qty = [edge r ->:Needs:-> i][0].qty;
        uses.append(
            UseView(
                id=jid(i),
                kind="ingredient",
                name=i.name,
                qty=qty,
                unit=i.unit,
                cost=qty * i.price,
                allergens=list(i.allergens),
            ),
        );
    }
    for s in [r ->:Includes:->] {
        qty = [edge r ->:Includes:-> s][0].servings;
        sk = jid(s);
        uses.append(
            UseView(
                id=sk,
                kind="recipe",
                name=s.name,
                qty=qty,
                unit="serving" if qty == 1 else "servings",
                cost=qty / max(s.servings, 1) * totals.cost[sk],
                allergens=[a for a in ALLERGENS if a in totals.traces[sk]],
            ),
        );
    }
    traces: list[AllergenTrace] = [];
    for a in ALLERGENS {
        if a not in totals.traces[key] {
            continue;
        }
        paths: list[str] = [];
        for p in totals.traces[key][a] {
            if p not in paths {
                paths.append(p);
            }
        }
        traces.append(
            AllergenTrace(
                allergen=a,
                direct=any([a in i.allergens for i in [r ->:Needs:->]]),
                recipes=[s.name for s in [r ->:Includes:->] if a in totals.traces[jid(s)]],
                paths=paths,
            ),
        );
    }
    return RecipeView(
        id=key,
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=uses,
        cost_total=totals.cost[key],
        cost_per_serving=totals.cost[key] / max(r.servings, 1),
        allergens=traces,
        used_in=used_in(r),
    );
}

impl check_recipe(name: str, servings: int) {
    if name.strip() == "" {
        raise RemoteRejected(detail="Give the recipe a name.");
    }
    if servings < 1 {
        raise RemoteRejected(detail="A recipe makes at least one serving.");
    }
}

impl list_recipes -> list[RecipeSummary] {
    totals = Rollup();
    for r in recipes() {
        r spawn totals;
    }
    return [recipe_summary(r, totals) for r in recipes()];
}

impl get_recipe(id: str) -> RecipeView {
    return recipe_view(find_recipe(id));
}

impl save_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeView {
    check_recipe(name, servings);
    same = recipe_named(name);
    kept = [s.strip() for s in steps if s.strip() != ""];
    if id == "" {
        if same is not None {
            raise RemoteRejected(detail=f"You already have a recipe called {same.name}.");
        }
        made = root ++> Recipe(name=name.strip(), servings=servings, steps=kept);
        return recipe_view(made);
    }
    r = find_recipe(id);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"You already have a recipe called {same.name}.");
    }
    r.name = name.strip();
    r.servings = servings;
    r.steps = kept;
    return recipe_view(r);
}

impl delete_recipe(id: str) -> bool {
    r = find_recipe(id);
    users = sorted([u.name for u in [r <-:Includes:<-]]);
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{r.name} is used in {', '.join(users)}. Take it out of those recipes first."
        );
    }
    remove(r);
    return True;
}

impl use_ingredient(recipe_id: str, ingredient_id: str, qty: float) -> RecipeView {
    if not qty > 0 {
        raise RemoteRejected(detail="The quantity must be more than zero.");
    }
    r = find_recipe(recipe_id);
    i = find_ingredient(ingredient_id);
    kept = [edge r ->:Needs:-> i];
    if len(kept) > 0 {
        kept[0].qty = qty;
    } else {
        r +>:Needs(qty=qty):+> i;
    }
    return recipe_view(r);
}

impl use_recipe(recipe_id: str, used_id: str, servings: float) -> RecipeView {
    if not servings > 0 {
        raise RemoteRejected(detail="The number of servings must be more than zero.");
    }
    r = find_recipe(recipe_id);
    s = find_recipe(used_id);
    loop = loop_through(r, s);
    if len(loop) > 0 {
        if len(loop) == 2 {
            raise RemoteRejected(detail=f"{r.name} can't use itself.");
        }
        raise RemoteRejected(
            detail=f"{r.name} can't use {s.name}: {s.name} already uses {r.name}, so they would "
                f"form a loop: {' → '.join(loop)}.",
        );
    }
    kept = [edge r ->:Includes:-> s];
    if len(kept) > 0 {
        kept[0].servings = servings;
    } else {
        r +>:Includes(servings=servings):+> s;
    }
    return recipe_view(r);
}

impl drop_use(recipe_id: str, used_id: str) -> RecipeView {
    r = find_recipe(recipe_id);
    for i in [r ->:Needs:->] {
        if jid(i) == used_id {
            r del ->:Needs:-> i;
        }
    }
    for s in [r ->:Includes:->] {
        if jid(s) == used_id {
            r del ->:Includes:-> s;
        }
    }
    return recipe_view(r);
}
