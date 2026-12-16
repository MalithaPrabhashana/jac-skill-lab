impl clean_allergens(given: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in [g.strip().lower() for g in given]];
}

impl my_ingredients -> list[Ingredient] {
    return [root --> [?:Ingredient]];
}

impl find_ingredient(id: str) -> Ingredient | None {
    for i in my_ingredients() {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl ingredient_named(name: str) -> Ingredient | None {
    for i in my_ingredients() {
        if i.name.strip().lower() == name.strip().lower() {
            return i;
        }
    }
    return None;
}

impl ingredient_info(i: Ingredient) -> IngredientInfo {
    return IngredientInfo(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=list(i.allergens),
        used_by=len([i <-:Uses:<-]),
    );
}

impl check_ingredient(name: str, unit: str, price: float) -> str {
    if name.strip() == "" {
        return "Give the ingredient a name.";
    }
    if unit not in UNITS {
        return "The unit must be g, ml or piece.";
    }
    if price < 0.0 {
        return "The price can't be negative.";
    }
    return "";
}

impl list_ingredients -> list[IngredientInfo] {
    return sorted(
        [ingredient_info(i) for i in my_ingredients()],
        key=lambda (x: IngredientInfo) -> str { x.name.lower() },
    );
}

impl save_ingredient(id: str, name: str, unit: str, price: float, allergens: list[str]) -> Saved {
    problem = check_ingredient(name, unit, price);
    if problem != "" {
        return Saved(ok=False, error=problem);
    }
    same = ingredient_named(name);
    if same is not None and jid(same) != id {
        return Saved(ok=False, error=f"Your larder already has {same.name}.");
    }
    if id == "" {
        made = root ++> Ingredient(
            name=name.strip(), unit=unit, price=price, allergens=clean_allergens(allergens)
        );
        return Saved(ok=True, id=jid(made));
    }
    found = find_ingredient(id);
    if found is None {
        return Saved(ok=False, error="That ingredient is not in your larder.");
    }
    found.name = name.strip();
    found.unit = unit;
    found.price = price;
    found.allergens = clean_allergens(allergens);
    return Saved(ok=True, id=id);
}

impl delete_ingredient(id: str) -> Saved {
    found = find_ingredient(id);
    if found is None {
        return Saved(ok=False, error="That ingredient is not in your larder.");
    }
    users = [f.name for f in [found <-:Uses:<-]];
    if users {
        return Saved(
            ok=False, error=f"{found.name} is used by {', '.join(users)}. Remove it there first."
        );
    }
    remove(found);
    return Saved(ok=True, id=id);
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

impl recipe_named(name: str) -> Recipe | None {
    for r in my_recipes() {
        if r.name.strip().lower() == name.strip().lower() {
            return r;
        }
    }
    return None;
}

impl find_food(id: str) -> Food | None {
    i = find_ingredient(id);
    if i is not None {
        return i;
    }
    return find_recipe(id);
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl check_recipe(name: str, servings: int) -> str {
    if name.strip() == "" {
        return "Give the recipe a name.";
    }
    if servings < 1 {
        return "A recipe makes at least 1 serving.";
    }
    return "";
}

impl recipe_summary(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=r.per_serving(),
        allergens=r.contains(),
        uses=len([r ->:Uses:->]),
    );
}

impl loop_through(parent: Recipe, child: Recipe) -> list[str] {
    if jid(parent) == jid(child) {
        return [parent.name, parent.name];
    }
    w = child spawn LoopFinder(goal=jid(parent), came={jid(child): ""});
    if len(w.path) == 0 {
        return [];
    }
    return [parent.name] + w.path;
}

impl used_in(r: Recipe) -> list[UsedInInfo] {
    direct = {jid(p) for p in [r <-:Uses:<-]};
    w = r spawn UsedIn(start=jid(r));
    return [UsedInInfo(id=jid(p), name=p.name, direct=jid(p) in direct) for p in w.found];
}

impl recipe_detail(r: Recipe) -> RecipeDetail {
    uses: list[UseInfo] = [];
    for e in [edge r ->:Uses:->] {
        for f in [e -->][?:Food] {
            uses.append(
                UseInfo(
                    item_id=jid(f),
                    kind="recipe" if isinstance(f, Recipe) else "ingredient",
                    name=f.name,
                    qty=e.qty,
                    unit=f.unit_word(),
                    cost=f.cost_for(e.qty),
                    allergens=f.contains(),
                ),
            );
        }
    }
    by_allergen: dict[str, list[list[str]]] = {};
    for t in r.trails() {
        known = by_allergen.get(t.allergen, []);
        if t.path not in known {
            by_allergen[t.allergen] = known + [t.path];
        }
    }
    total = r.total_cost();
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=uses,
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=[
            AllergenInfo(allergen=a, trails=by_allergen[a])
            for a in ALLERGENS
            if a in by_allergen
        ],
        used_in=used_in(r),
    );
}

impl list_recipes -> list[RecipeSummary] {
    return sorted(
        [recipe_summary(r) for r in my_recipes()],
        key=lambda (x: RecipeSummary) -> str { x.name.lower() },
    );
}

impl get_recipe(id: str) -> RecipeDetail | None {
    r = find_recipe(id);
    if r is None {
        return None;
    }
    return recipe_detail(r);
}

impl save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Saved {
    problem = check_recipe(name, servings);
    if problem != "" {
        return Saved(ok=False, error=problem);
    }
    same = recipe_named(name);
    if same is not None and jid(same) != id {
        return Saved(ok=False, error=f"You already have a recipe called {same.name}.");
    }
    if id == "" {
        made = root ++> Recipe(name=name.strip(), servings=servings, steps=clean_steps(steps));
        return Saved(ok=True, id=jid(made));
    }
    r = find_recipe(id);
    if r is None {
        return Saved(ok=False, error="That recipe is not yours.");
    }
    r.name = name.strip();
    r.servings = servings;
    r.steps = clean_steps(steps);
    return Saved(ok=True, id=id);
}

impl delete_recipe(id: str) -> Saved {
    r = find_recipe(id);
    if r is None {
        return Saved(ok=False, error="That recipe is not yours.");
    }
    users = [p.name for p in [r <-:Uses:<-]];
    if users {
        return Saved(
            ok=False, error=f"{r.name} is used by {', '.join(users)}. Remove it there first."
        );
    }
    remove(r);
    return Saved(ok=True, id=id);
}

impl set_use(recipe_id: str, item_id: str, qty: float) -> Saved {
    r = find_recipe(recipe_id);
    if r is None {
        return Saved(ok=False, error="That recipe is not yours.");
    }
    f = find_food(item_id);
    if f is None {
        return Saved(ok=False, error="Pick an ingredient or a recipe from your own.");
    }
    if qty <= 0.0 {
        return Saved(ok=False, error="The quantity must be more than 0.");
    }
    if isinstance(f, Recipe) {
        loop = loop_through(r, f);
        if loop {
            return Saved(
                ok=False,
                error="That would make a loop, so it was not added: " + " → ".join(loop) + ".",
            );
        }
    }
    kept = [edge r ->:Uses:-> f];
    if kept {
        kept[0].qty = qty;
    } else {
        r +>:Uses(qty=qty):+> f;
    }
    return Saved(ok=True, id=recipe_id);
}

impl remove_use(recipe_id: str, item_id: str) -> Saved {
    r = find_recipe(recipe_id);
    if r is None {
        return Saved(ok=False, error="That recipe is not yours.");
    }
    for f in [r ->:Uses:->] {
        if jid(f) == item_id {
            r del ->:Uses:-> f;
        }
    }
    return Saved(ok=True, id=recipe_id);
}

impl Food.cost_for(qty: float) -> float {
    return 0.0;
}

impl Food.unit_word -> str {
    return "";
}

impl Ingredient.cost_for(qty: float) -> float {
    return qty * self.price;
}

impl Ingredient.unit_word -> str {
    return self.unit;
}

impl Recipe.cost_for(qty: float) -> float {
    return qty * self.per_serving();
}

impl Recipe.unit_word -> str {
    return "servings";
}

impl Recipe.total_cost -> float {
    total = 0.0;
    for e in [edge self ->:Uses:->] {
        for f in [e -->][?:Food] {
            total += f.cost_for(e.qty);
        }
    }
    return total;
}

impl Recipe.per_serving -> float {
    return self.total_cost() / max(self.servings, 1);
}

impl Recipe.trails -> list[Trail] {
    out: list[Trail] = [];
    for f in [self ->:Uses:->] {
        if isinstance(f, Ingredient) {
            for a in f.allergens {
                out.append(Trail(allergen=a, path=[f.name]));
            }
        } elif isinstance(f, Recipe) {
            for t in f.trails() {
                out.append(Trail(allergen=t.allergen, path=[f.name] + t.path));
            }
        }
    }
    return out;
}

impl Recipe.contains -> list[str] {
    found = {t.allergen for t in self.trails()};
    return [a for a in ALLERGENS if a in found];
}

impl UsedIn.climb with Recipe entry {
    me = jid(here);
    if me in self.seen {
        return;
    }
    self.seen.add(me);
    if me != self.start {
        self.found.append(here);
    }
    visit [here <-:Uses:<-];
}

impl LoopFinder.step with Recipe entry {
    me = jid(here);
    self.names[me] = here.name;
    if me == self.goal {
        trail: list[str] = [];
        at = me;
        while at != "" {
            trail = [self.names[at]] + trail;
            at = self.came[at];
        }
        self.path = trail;
        disengage;
    }
    for n in [here ->:Uses:-> [?:Recipe]] {
        k = jid(n);
        if k not in self.came {
            self.came[k] = me;
            visit n;
        }
    }
}

impl Food.contains -> list[str] {
    return [];
}

impl Ingredient.contains -> list[str] {
    return list(self.allergens);
}
