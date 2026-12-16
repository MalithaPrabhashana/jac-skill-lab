impl FindPath.step with Recipe entry {
    id = jid(here);
    if id in self.seen {
        skip;
    }
    self.seen.add(id);
    self.names[id] = here.name;
    if id == self.target {
        self.found = True;
        disengage;
    }
    for nxt in [here ->:UsesRecipe:->] {
        nid = jid(nxt);
        if nid not in self.seen and nid not in self.prev {
            self.prev[nid] = id;
        }
    }
    visit [->:UsesRecipe:->];
}

impl UsedIn.step with Recipe entry {
    id = jid(here);
    if id in self.seen {
        skip;
    }
    self.seen.add(id);
    self.names[id] = here.name;
    if id != self.start {
        self.order.append(id);
    }
    for up in [here <-:UsesRecipe:<-] {
        uid = jid(up);
        if uid not in self.seen and uid not in self.prev {
            self.prev[uid] = id;
            self.depth[uid] = self.depth.get(id, 0) + 1;
        }
    }
    visit [<-:UsesRecipe:<-];
}

impl my_recipes -> list[Recipe] {
    return [root --> [?:Recipe]];
}

impl find_recipe(id: str) -> Recipe | None {
    for r in my_recipes() {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl must_find(id: str) -> Recipe {
    r = find_recipe(id);
    if r is None {
        raise RemoteRejected(detail="That recipe isn't in your larder.");
    }
    return r;
}

impl recipe_named(called: str) -> Recipe | None {
    key = called.strip().lower();
    for r in my_recipes() {
        if r.name.lower() == key {
            return r;
        }
    }
    return None;
}

impl check_recipe(name: str, servings: int) -> str {
    if name.strip() == "" {
        return "A recipe needs a name.";
    }
    if servings < 1 or servings > 1000 {
        return "Servings must be between 1 and 1000.";
    }
    return "";
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl total_cost(r: Recipe, memo: dict[str, float]) -> float {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    memo[key] = 0.0;
    total = 0.0;
    for i in [r ->:UsesIngredient:->] {
        for e in [edge r ->:UsesIngredient:-> i] {
            total += e.qty * i.price;
        }
    }
    for s in [r ->:UsesRecipe:->] {
        for f in [edge r ->:UsesRecipe:-> s] {
            total += f.qty * serving_cost(s, memo);
        }
    }
    memo[key] = total;
    return total;
}

impl serving_cost(r: Recipe, memo: dict[str, float]) -> float {
    return total_cost(r, memo) / max(r.servings, 1);
}

impl traces(r: Recipe, memo: dict[str, list[Trace]]) -> list[Trace] {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    memo[key] = [];
    found: list[Trace] = [];
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            found.append(Trace(allergen=a, path=[i.name]));
        }
    }
    for s in [r ->:UsesRecipe:->] {
        for t in traces(s, memo) {
            found.append(Trace(allergen=t.allergen, path=[s.name] + t.path));
        }
    }
    memo[key] = found;
    return found;
}

impl allergens_of(r: Recipe) -> list[str] {
    present = {t.allergen for t in traces(r, {})};
    return [a for a in ALLERGENS if a in present];
}

impl allergen_infos(r: Recipe) -> list[AllergenInfo] {
    all = traces(r, {});
    infos: list[AllergenInfo] = [];
    for a in ALLERGENS {
        mine = [t for t in all if t.allergen == a];
        if len(mine) == 0 {
            continue;
        }
        seen: set[str] = set();
        sources: list[AllergenSource] = [];
        via: list[str] = [];
        direct = False;
        for t in mine {
            key = " > ".join(t.path);
            if key in seen {
                continue;
            }
            seen.add(key);
            if len(t.path) == 1 {
                direct = True;
                sources.append(AllergenSource(via="", ingredient=t.path[0], path=t.path));
            } else {
                if t.path[0] not in via {
                    via.append(t.path[0]);
                }
                sources.append(AllergenSource(via=t.path[0], ingredient=t.path[-1], path=t.path));
            }
        }
        infos.append(AllergenInfo(allergen=a, direct=direct, via=via, sources=sources));
    }
    return infos;
}

impl allergen_ingredients(r: Recipe, allergen: str) -> list[str] {
    names: list[str] = [];
    for t in traces(r, {}) {
        if t.allergen == allergen and t.path[-1] not in names {
            names.append(t.path[-1]);
        }
    }
    return names;
}

impl loop_between(parent: Recipe, child: Recipe) -> list[str] {
    if jid(parent) == jid(child) {
        return [parent.name, parent.name];
    }
    w = child spawn FindPath(target=jid(parent));
    if not w.found {
        return [];
    }
    cur = jid(parent);
    ids = [cur];
    while cur in w.prev {
        cur = w.prev[cur];
        ids.insert(0, cur);
    }
    return [parent.name] + [w.names[i] for i in ids];
}

impl used_in_of(r: Recipe) -> list[UsedInView] {
    start = jid(r);
    w = r spawn UsedIn(start=start);
    found: list[UsedInView] = [];
    for id in w.order {
        chain = [w.names[id]];
        cur = id;
        while cur in w.prev and cur != start {
            cur = w.prev[cur];
            chain.append(w.names[cur]);
        }
        found.append(UsedInView(id=id, name=w.names[id], depth=w.depth.get(id, 1), path=chain));
    }
    return found;
}

impl uses_of(r: Recipe) -> list[UseView] {
    memo: dict[str, float] = {};
    found: list[UseView] = [];
    for i in sorted(
        [r ->:UsesIngredient:->], key=lambda (x: Ingredient) -> str { x.name.lower() }
    ) {
        for e in [edge r ->:UsesIngredient:-> i] {
            found.append(
                UseView(
                    id=jid(e),
                    kind="ingredient",
                    target_id=jid(i),
                    name=i.name,
                    qty=e.qty,
                    unit=i.unit,
                    cost=e.qty * i.price,
                    allergens=i.allergens,
                ),
            );
        }
    }
    for s in sorted([r ->:UsesRecipe:->], key=lambda (x: Recipe) -> str { x.name.lower() }) {
        for f in [edge r ->:UsesRecipe:-> s] {
            found.append(
                UseView(
                    id=jid(f),
                    kind="recipe",
                    target_id=jid(s),
                    name=s.name,
                    qty=f.qty,
                    unit="serving" if f.qty == 1 else "servings",
                    cost=f.qty * serving_cost(s, memo),
                    allergens=allergens_of(s),
                ),
            );
        }
    }
    return found;
}

impl recipe_summary(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r, {}),
        allergens=allergens_of(r),
        uses=len([r -->]),
        used_in=len([r <-:UsesRecipe:<-]),
    );
}

impl recipe_detail(r: Recipe) -> RecipeDetail {
    total = total_cost(r, {});
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses_of(r),
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergen_infos(r),
        used_in=used_in_of(r),
    );
}

impl make_recipe(name: str, servings: int, steps: list[str]) -> Recipe {
    problem = check_recipe(name, servings);
    if problem != "" {
        raise RemoteRejected(detail=problem);
    }
    if recipe_named(name) is not None {
        raise RemoteRejected(detail=f"You already have a recipe called '{name.strip()}'.");
    }
    return root ++> Recipe(name=name.strip(), servings=servings, steps=clean_steps(steps));
}

impl connect_use(r: Recipe, kind: str, target_id: str, qty: float) {
    if qty <= 0 {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        if i is None {
            raise RemoteRejected(detail="That ingredient isn't in your larder.");
        }
        if len([edge r ->:UsesIngredient:-> i]) > 0 {
            raise RemoteRejected(
                detail=f"{r.name} already uses {i.name}. Change its quantity instead."
            );
        }
        r +>:UsesIngredient(qty=qty):+> i;
    } elif kind == "recipe" {
        s = find_recipe(target_id);
        if s is None {
            raise RemoteRejected(detail="That recipe isn't in your larder.");
        }
        loop = loop_between(r, s);
        if len(loop) > 0 {
            if len(loop) == 2 {
                raise RemoteRejected(detail=f"{r.name} can't use itself.");
            }
            raise RemoteRejected(
                detail=f"{r.name} can't use {s.name}: that would make a loop, "
                    + " → ".join(loop)
                    + ".",
            );
        }
        if len([edge r ->:UsesRecipe:-> s]) > 0 {
            raise RemoteRejected(
                detail=f"{r.name} already uses {s.name}. Change its quantity instead."
            );
        }
        r +>:UsesRecipe(qty=qty):+> s;
    } else {
        raise RemoteRejected(detail="A use is of an ingredient or of a recipe.");
    }
}

impl list_recipes -> list[RecipeSummary] {
    found = sorted(my_recipes(), key=lambda (r: Recipe) -> str { r.name.lower() });
    return [recipe_summary(r) for r in found];
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary {
    return recipe_summary(make_recipe(name, servings, steps));
}

impl get_recipe(id: str) -> RecipeDetail {
    return recipe_detail(must_find(id));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = must_find(id);
    problem = check_recipe(name, servings);
    if problem != "" {
        raise RemoteRejected(detail=problem);
    }
    same = recipe_named(name);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"You already have a recipe called '{name.strip()}'.");
    }
    r.name = name.strip();
    r.servings = servings;
    r.steps = clean_steps(steps);
    return recipe_detail(r);
}

impl delete_recipe(id: str) -> bool {
    r = find_recipe(id);
    if r is None {
        return False;
    }
    del r;
    return True;
}

impl use_options(id: str) -> list[UseOption] {
    options: list[UseOption] = [];
    for i in sorted(my_ingredients(), key=lambda (x: Ingredient) -> str { x.name.lower() }) {
        options.append(UseOption(id=jid(i), kind="ingredient", name=i.name, unit=i.unit));
    }
    for r in sorted(my_recipes(), key=lambda (x: Recipe) -> str { x.name.lower() }) {
        if jid(r) != id {
            options.append(UseOption(id=jid(r), kind="recipe", name=r.name, unit="servings"));
        }
    }
    return options;
}

impl add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail {
    r = must_find(recipe_id);
    connect_use(r, kind, target_id, qty);
    return recipe_detail(r);
}

impl set_use_qty(recipe_id: str, use_id: str, qty: float) -> RecipeDetail {
    r = must_find(recipe_id);
    if qty <= 0 {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            e.qty = qty;
        }
    }
    for f in [edge r ->:UsesRecipe:->] {
        if jid(f) == use_id {
            f.qty = qty;
        }
    }
    return recipe_detail(r);
}

impl remove_use(recipe_id: str, use_id: str) -> RecipeDetail {
    r = must_find(recipe_id);
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            del e;
        }
    }
    for f in [edge r ->:UsesRecipe:->] {
        if jid(f) == use_id {
            del f;
        }
    }
    return recipe_detail(r);
}
