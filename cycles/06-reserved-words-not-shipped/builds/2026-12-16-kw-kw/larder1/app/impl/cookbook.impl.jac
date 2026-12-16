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

impl FindPath.step with Recipe entry {
    key = jid(here);
    self.names[key] = here.name;
    if key == self.target {
        self.reached = True;
        disengage;
    }
    for child in [here ->:UsesRecipe:->] {
        if jid(child) not in self.came_from {
            self.came_from[jid(child)] = key;
            visit child;
        }
    }
}

impl recipes -> list[Recipe] {
    return sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
}

impl find_recipe(id: str) -> Recipe {
    found = jobj(id);
    if isinstance(found, Recipe) and found in [root --> [?:Recipe]] {
        return found;
    }
    raise RemoteRejected(detail="That recipe is not in your cookbook.");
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

impl path_between(start: Recipe, goal: Recipe) -> list[str] {
    walk = start spawn FindPath(target=jid(goal));
    if not walk.reached {
        return [];
    }
    trail: list[str] = [];
    key = jid(goal);
    while key != jid(start) {
        trail = [walk.names[key]] + trail;
        key = walk.came_from[key];
    }
    return [start.name] + trail;
}

impl used_in(r: Recipe) -> list[RecipeRef] {
    walk = r spawn UsedIn(start=jid(r));
    direct = [jid(p) for p in [r <-:UsesRecipe:<-]];
    refs = [RecipeRef(id=jid(p), name=p.name, direct=jid(p) in direct) for p in walk.found];
    return sorted(
        refs, key=lambda (x: RecipeRef) -> str { ("0" if x.direct else "1") + x.name.lower() }
    );
}

impl batch_cost(r: Recipe) -> float {
    total = 0.0;
    for (e, ing) in zip([edge r ->:UsesIngredient:->], [r ->:UsesIngredient:->]) {
        total += e.qty * ing.price;
    }
    for (link, sub) in zip([edge r ->:UsesRecipe:->], [r ->:UsesRecipe:->]) {
        total += link.qty / max(sub.servings, 1) * batch_cost(sub);
    }
    return total;
}

impl per_serving(r: Recipe) -> float {
    return batch_cost(r) / max(r.servings, 1);
}

impl gather_allergens(r: Recipe, trail: list[str], into: dict[str, list[AllergenSource]]) {
    for ing in [r ->:UsesIngredient:->] {
        for a in ing.allergens {
            if a not in into {
                into[a] = [];
            }
            seen = [s for s in into[a] if s.ingredient == ing.name and s.path == trail];
            if len(seen) == 0 {
                into[a].append(AllergenSource(ingredient=ing.name, path=trail));
            }
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        gather_allergens(sub, trail + [sub.name], into);
    }
}

impl allergens_of(r: Recipe) -> list[AllergenView] {
    found: dict[str, list[AllergenSource]] = {};
    gather_allergens(r, [], found);
    return [AllergenView(allergen=a, sources=found[a]) for a in ALLERGENS if a in found];
}

impl unpriced_in(r: Recipe, into: list[str]) {
    for ing in [r ->:UsesIngredient:->] {
        if ing.price == 0 and ing.name not in into {
            into.append(ing.name);
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        unpriced_in(sub, into);
    }
}

impl ingredient_totals(r: Recipe, batches: float, into: dict[str, float]) {
    for (e, ing) in zip([edge r ->:UsesIngredient:->], [r ->:UsesIngredient:->]) {
        key = jid(ing);
        into[key] = into.get(key, 0.0) + e.qty * batches;
    }
    for (link, sub) in zip([edge r ->:UsesRecipe:->], [r ->:UsesRecipe:->]) {
        ingredient_totals(sub, batches * link.qty / max(sub.servings, 1), into);
    }
}

impl recipe_card(r: Recipe) -> RecipeCard {
    return RecipeCard(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=per_serving(r),
        allergens=[a.allergen for a in allergens_of(r)],
        uses=len([r -->]),
    );
}

impl recipe_detail_of(r: Recipe) -> RecipeDetail {
    uses: list[UseView] = [];
    for (e, ing) in zip([edge r ->:UsesIngredient:->], [r ->:UsesIngredient:->]) {
        uses.append(
            UseView(
                kind="ingredient",
                id=jid(ing),
                name=ing.name,
                qty=e.qty,
                unit=ing.unit,
                cost=e.qty * ing.price,
                allergens=ing.allergens,
            ),
        );
    }
    for (link, sub) in zip([edge r ->:UsesRecipe:->], [r ->:UsesRecipe:->]) {
        uses.append(
            UseView(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                qty=link.qty,
                unit="servings",
                cost=link.qty / max(sub.servings, 1) * batch_cost(sub),
                allergens=[a.allergen for a in allergens_of(sub)],
            ),
        );
    }
    missing: list[str] = [];
    unpriced_in(r, missing);
    total = batch_cost(r);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        batch_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergens_of(r),
        used_in=used_in(r),
        unpriced=sorted(missing),
    );
}

impl check_form(form: RecipeForm) -> str {
    called = clean_name(form.name);
    if called == "" {
        raise RemoteRejected(detail="Give the recipe a name.");
    }
    if form.servings < 1 or form.servings > 1000 {
        raise RemoteRejected(detail="Servings must be between 1 and 1000.");
    }
    return called;
}

impl make_recipe(form: RecipeForm) -> Recipe {
    called = check_form(form);
    if recipe_named(called) is not None {
        raise RemoteRejected(detail=f"You already have a recipe called {called}.");
    }
    steps = [s.strip() for s in form.steps if s.strip() != ""];
    return root ++> Recipe(name=called, servings=form.servings, steps=steps);
}

impl add_use(r: Recipe, kind: str, target_id: str, qty: float) {
    if qty <= 0 {
        raise RemoteRejected(detail="The quantity must be more than zero.");
    }
    if kind == "ingredient" {
        ing = find_ingredient(target_id);
        found = [edge r ->:UsesIngredient:-> ing];
        if len(found) > 0 {
            found[0].qty = qty;
        } else {
            r +>:UsesIngredient(qty=qty):+> ing;
        }
        return;
    }
    if kind != "recipe" {
        raise RemoteRejected(detail="A recipe uses an ingredient or another recipe.");
    }
    sub = find_recipe(target_id);
    if sub is r {
        raise RemoteRejected(detail=f"{r.name} can't use itself.");
    }
    loop = path_between(sub, r);
    if len(loop) > 0 {
        raise RemoteRejected(
            detail=f"{r.name} can't use {sub.name}: that would make a loop, "
                f"{' → '.join([r.name] + loop)}.",
        );
    }
    found_sub = [edge r ->:UsesRecipe:-> sub];
    if len(found_sub) > 0 {
        found_sub[0].qty = qty;
    } else {
        r +>:UsesRecipe(qty=qty):+> sub;
    }
}

impl recipe_cards -> list[RecipeCard] {
    return [recipe_card(r) for r in recipes()];
}

impl edit_recipe(form: RecipeForm) -> Recipe {
    r = find_recipe(form.id);
    called = check_form(form);
    same = recipe_named(called);
    if same is not None and same is not r {
        raise RemoteRejected(detail=f"You already have a recipe called {called}.");
    }
    r.name = called;
    r.servings = form.servings;
    r.steps = [s.strip() for s in form.steps if s.strip() != ""];
    return r;
}

impl drop_recipe(id: str) {
    r = find_recipe(id);
    users = [p.name for p in [r <-:UsesRecipe:<-]];
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{r.name} is used in {', '.join(sorted(users))}. Take it out of those recipes "
                f"first.",
        );
    }
    remove(r);
}

impl take_use(r: Recipe, kind: str, target_id: str) {
    if kind == "ingredient" {
        r del ->:UsesIngredient:-> find_ingredient(target_id);
    } else {
        r del ->:UsesRecipe:-> find_recipe(target_id);
    }
}

impl use_options_for(r: Recipe) -> UseOptions {
    return UseOptions(
        ingredients=[ingredient_view(i) for i in ingredients()],
        recipes=[RecipeRef(id=jid(x), name=x.name) for x in recipes() if x is not r],
    );
}

impl ingredient_views -> list[IngredientView] {
    views: list[IngredientView] = [];
    for i in ingredients() {
        v = ingredient_view(i);
        v.used_in = sorted([r.name for r in [i <-:UsesIngredient:<-]]);
        views.append(v);
    }
    return views;
}

impl drop_ingredient(id: str) {
    i = find_ingredient(id);
    users = [r.name for r in [i <-:UsesIngredient:<-]];
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{i.name} is used in {', '.join(sorted(users))}. Take it out of those recipes "
                f"first.",
        );
    }
    remove(i);
}
