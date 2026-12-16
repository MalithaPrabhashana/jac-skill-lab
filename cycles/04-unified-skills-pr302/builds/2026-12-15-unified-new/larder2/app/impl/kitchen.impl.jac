impl done(id: str = "", message: str = "") -> Outcome {
    return Outcome(ok=True, message=message, id=id, loop=[]);
}

impl refused(message: str, loop: list[str] = []) -> Outcome {
    return Outcome(ok=False, message=message, id="", loop=loop);
}

impl same_name(a: str, b: str) -> bool {
    return a.strip().lower() == b.strip().lower();
}

impl my_ingredients -> list[Ingredient] {
    return sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
}

impl my_recipes -> list[Recipe] {
    return sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
}

impl find_ingredient(id: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl find_recipe(id: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl ingredient_called(called: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if same_name(i.name, called) {
            return i;
        }
    }
    return None;
}

impl recipe_called(called: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if same_name(r.name, called) {
            return r;
        }
    }
    return None;
}

impl ingredient_problem(
    name: str, unit: str, price: float, allergens: list[str], keep: str
) -> str {
    if name.strip() == "" {
        return "Give the ingredient a name.";
    }
    if len(name.strip()) > 80 {
        return "Keep the name under 80 characters.";
    }
    if unit not in UNITS {
        return "The unit must be g, ml or piece.";
    }
    if price < 0.0 {
        return "The price can't be negative.";
    }
    for a in allergens {
        if a not in ALLERGENS {
            return f"'{a}' is not one of the allergens Larder tracks.";
        }
    }
    other = ingredient_called(name);
    if other is not None and jid(other) != keep {
        return f"You already have an ingredient called '{other.name}'.";
    }
    return "";
}

impl clean_allergens(allergens: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in allergens];
}

impl ingredient_info(i: Ingredient) -> IngredientInfo {
    users = sorted([r.name for r in [i <-:UsesIngredient:<-]]);
    return IngredientInfo(
        id=jid(i), name=i.name, unit=i.unit, price=i.price, allergens=i.allergens, used_by=users
    );
}

impl Tally.add(i: Ingredient, amount: float) {
    key = jid(i);
    self.items[key] = i;
    self.qty[key] = self.qty.get(key, 0.0) + amount;
}

impl Tally.cost -> float {
    total = 0.0;
    for (key, q) in self.qty.items() {
        total += q * self.items[key].price;
    }
    return total;
}

impl LoopFinder.step with Recipe entry {
    me = jid(here);
    self.names[me] = here.name;
    if me not in self.came {
        self.came[me] = "";
    }
    if me == self.target {
        self.found = True;
        disengage;
    }
    fresh: list[Recipe] = [];
    for nxt in [here ->:UsesRecipe:->] {
        key = jid(nxt);
        if key not in self.came {
            self.came[key] = me;
            fresh.append(nxt);
        }
    }
    visit fresh;
}

impl UsersOf.step with Recipe entry {
    me = jid(here);
    if me in self.seen {
        return;
    }
    self.seen[me] = True;
    if me != self.start {
        self.found.append(here);
    }
    visit [here <-:UsesRecipe:<-];
}

impl recipe_problem(name: str, servings: int, keep: str) -> str {
    if name.strip() == "" {
        return "Give the recipe a name.";
    }
    if len(name.strip()) > 100 {
        return "Keep the name under 100 characters.";
    }
    if servings < 1 or servings > 1000 {
        return "Servings must be a whole number from 1 to 1000.";
    }
    other = recipe_called(name);
    if other is not None and jid(other) != keep {
        return f"You already have a recipe called '{other.name}'.";
    }
    return "";
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl ingredient_uses(r: Recipe) -> list[IngredientUse] {
    found: list[IngredientUse] = [];
    for e in [edge r ->:UsesIngredient:->] {
        ends = [e -->][?:Ingredient];
        if len(ends) > 0 {
            found.append(IngredientUse(link=e, item=ends[0]));
        }
    }
    return sorted(found, key=lambda (u: IngredientUse) -> str { u.item.name.lower() });
}

impl recipe_uses(r: Recipe) -> list[RecipeUse] {
    found: list[RecipeUse] = [];
    for e in [edge r ->:UsesRecipe:->] {
        ends = [e -->][?:Recipe];
        if len(ends) > 0 {
            found.append(RecipeUse(link=e, item=ends[0]));
        }
    }
    return sorted(found, key=lambda (u: RecipeUse) -> str { u.item.name.lower() });
}

impl loop_through(parent: Recipe, child: Recipe) -> list[str] {
    if jid(parent) == jid(child) {
        return [parent.name, parent.name];
    }
    walk = child spawn LoopFinder(target=jid(parent));
    if not walk.found {
        return [];
    }
    chain: list[str] = [];
    cur = jid(parent);
    while cur != "" {
        chain.insert(0, walk.names[cur]);
        cur = walk.came[cur];
    }
    return [parent.name] + chain;
}

impl users_of(r: Recipe) -> list[RecipeRef] {
    direct = {jid(p): True for p in [r <-:UsesRecipe:<-]};
    walk = r spawn UsersOf(start=jid(r));
    refs = [RecipeRef(id=jid(p), name=p.name, direct=jid(p) in direct) for p in walk.found];
    return sorted(
        refs, key=lambda (x: RecipeRef) -> tuple[bool, str] { (not x.direct, x.name.lower()) }
    );
}

impl expand(r: Recipe, factor: float, into: Tally, depth: int = 0) {
    if depth > 64 {
        return;
    }
    for u in ingredient_uses(r) {
        into.add(u.item, u.link.qty * factor);
    }
    for s in recipe_uses(r) {
        inner = s.item;
        expand(inner, factor * s.link.qty / float(max(inner.servings, 1)), into, depth + 1);
    }
}

impl total_cost(r: Recipe) -> float {
    t = Tally();
    expand(r, 1.0, t);
    return t.cost();
}

impl serving_cost(r: Recipe) -> float {
    return total_cost(r) / float(max(r.servings, 1));
}

impl allergen_chains(r: Recipe, depth: int = 0) -> dict[str, list[list[str]]] {
    out: dict[str, list[list[str]]] = {};
    if depth > 64 {
        return out;
    }
    for u in ingredient_uses(r) {
        for a in u.item.allergens {
            out[a] = out.get(a, []) + [[u.item.name]];
        }
    }
    for s in recipe_uses(r) {
        inner = allergen_chains(s.item, depth + 1);
        for (a, chains) in inner.items() {
            out[a] = out.get(a, []) + [[s.item.name] + c for c in chains];
        }
    }
    return out;
}

impl allergen_report(r: Recipe) -> list[AllergenInfo] {
    chains = allergen_chains(r);
    report_list: list[AllergenInfo] = [];
    for a in ALLERGENS {
        if a not in chains {
            continue;
        }
        seen: dict[str, bool] = {};
        sources: list[AllergenSource] = [];
        for c in chains[a] {
            key = " > ".join(c);
            if key in seen {
                continue;
            }
            seen[key] = True;
            sources.append(AllergenSource(via=c[0] if len(c) > 1 else "", chain=c));
        }
        report_list.append(AllergenInfo(allergen=a, sources=sources));
    }
    return report_list;
}

impl recipe_info(r: Recipe) -> RecipeInfo {
    uses = len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]);
    return RecipeInfo(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        uses=uses,
        cost_per_serving=serving_cost(r),
        allergens=[a.allergen for a in allergen_report(r)],
    );
}

impl recipe_detail_of(r: Recipe) -> RecipeDetail {
    lines: list[UseLine] = [];
    for u in recipe_uses(r) {
        lines.append(
            UseLine(
                kind="recipe",
                id=jid(u.item),
                name=u.item.name,
                qty=u.link.qty,
                unit="serving" if u.link.qty == 1.0 else "servings",
                cost=u.link.qty * serving_cost(u.item),
            ),
        );
    }
    for g in ingredient_uses(r) {
        lines.append(
            UseLine(
                kind="ingredient",
                id=jid(g.item),
                name=g.item.name,
                qty=g.link.qty,
                unit=g.item.unit,
                cost=g.link.qty * g.item.price,
            ),
        );
    }
    whole = total_cost(r);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=lines,
        total_cost=whole,
        cost_per_serving=whole / float(max(r.servings, 1)),
        allergens=allergen_report(r),
        used_in=users_of(r),
    );
}

impl my_plan -> list[PlanEntry] {
    return [p for p in [root --> [?:PlanEntry]] if planned_recipe(p) is not None];
}

impl planned_recipe(p: PlanEntry) -> Recipe | None {
    found = [p ->:Cooks:->];
    return found[0] if len(found) > 0 else None;
}

impl find_entry(id: str) -> PlanEntry | None {
    for p in [root --> [?:PlanEntry]] {
        if jid(p) == id {
            return p;
        }
    }
    return None;
}

impl shop_for(entries: list[PlanEntry]) -> ShoppingList {
    t = Tally();
    needed_by: dict[str, list[str]] = {};
    meals = 0;
    for p in entries {
        dish = planned_recipe(p);
        if dish is None {
            continue;
        }
        meals += 1;
        part = Tally();
        expand(dish, p.servings / float(max(dish.servings, 1)), part);
        for (key, q) in part.qty.items() {
            t.add(part.items[key], q);
            names = needed_by.get(key, []);
            if dish.name not in names {
                needed_by[key] = names + [dish.name];
            }
        }
    }
    items: list[ShopItem] = [];
    for (key, q) in t.qty.items() {
        i = t.items[key];
        items.append(
            ShopItem(
                id=key,
                name=i.name,
                unit=i.unit,
                qty=q,
                price=i.price,
                cost=q * i.price,
                recipes=sorted(needed_by.get(key, [])),
            ),
        );
    }
    items = sorted(items, key=lambda (s: ShopItem) -> str { s.name.lower() });
    return ShoppingList(items=items, total=t.cost(), meals=meals);
}
