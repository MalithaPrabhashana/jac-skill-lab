impl tidy(text: str) -> str {
    return " ".join(text.split());
}

impl same_name(a: str, b: str) -> bool {
    return tidy(a).lower() == tidy(b).lower();
}

impl ingredient_problem(name: str, unit: str, price: float, allergens: list[str]) -> str {
    if tidy(name) == "" {
        return "Give the ingredient a name.";
    }
    if len(tidy(name)) > 80 {
        return "Keep the name under 80 characters.";
    }
    if unit not in UNITS {
        return f"The unit must be one of {', '.join(UNITS)}.";
    }
    if price < 0 {
        return "The price can't be negative.";
    }
    for a in allergens {
        if a not in ALLERGENS {
            return f"'{a}' is not an allergen Larder knows: {', '.join(ALLERGENS)}.";
        }
    }
    return "";
}

impl sorted_allergens(allergens: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in allergens];
}

impl ingredient_info(i: Ingredient, used_by: list[str]) -> IngredientInfo {
    return IngredientInfo(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=sorted_allergens(i.allergens),
        used_by=used_by,
    );
}

impl FindWay.step with Recipe entry {
    key = jid(here);
    self.names[key] = here.name;
    if key == self.goal {
        self.reached = True;
        disengage;
    }
    fresh: list[Recipe] = [];
    for nxt in [here ->:UsesRecipe:->] {
        k = jid(nxt);
        if k not in self.back {
            self.back[k] = key;
            fresh.append(nxt);
        }
    }
    visit fresh;
}

impl UsedIn.climb with Recipe entry {
    key = jid(here);
    if key in self.seen {
        skip;
    }
    self.seen.add(key);
    if key != self.start {
        self.found.append(here);
    }
    visit [here <-:UsesRecipe:<-];
}

impl recipe_problem(name: str, servings: int, steps: list[str]) -> str {
    if tidy(name) == "" {
        return "Give the recipe a name.";
    }
    if len(tidy(name)) > 100 {
        return "Keep the name under 100 characters.";
    }
    if servings < 1 or servings > 1000 {
        return "A recipe makes between 1 and 1000 servings.";
    }
    if len(steps) > 200 {
        return "That's a lot of steps: keep it under 200.";
    }
    return "";
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl loop_path(parent: Recipe, child: Recipe) -> list[str] {
    if jid(parent) == jid(child) {
        return [parent.name, parent.name];
    }
    w = child spawn FindWay(goal=jid(parent), back={jid(child): ""});
    if not w.reached {
        return [];
    }
    seq: list[str] = [];
    k = jid(parent);
    while k != "" {
        seq.insert(0, w.names[k]);
        k = w.back[k];
    }
    return [parent.name] + seq;
}

impl ingredient_uses(r: Recipe) -> list[UsesIngredient] {
    return [edge r ->:UsesIngredient:->];
}

impl recipe_uses(r: Recipe) -> list[UsesRecipe] {
    return [edge r ->:UsesRecipe:->];
}

impl ingredient_of(e: UsesIngredient) -> Ingredient {
    return [e -->][?:Ingredient][0];
}

impl recipe_of(e: UsesRecipe) -> Recipe {
    return [e -->][?:Recipe][0];
}

impl batch_cost(r: Recipe, memo: dict[str, float]) -> float {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    memo[key] = 0.0;
    total = 0.0;
    for e in ingredient_uses(r) {
        total += ingredient_of(e).price * e.qty;
    }
    for u in recipe_uses(r) {
        total += serving_cost(recipe_of(u), memo) * u.servings;
    }
    memo[key] = total;
    return total;
}

impl serving_cost(r: Recipe, memo: dict[str, float]) -> float {
    return batch_cost(r, memo) / max(r.servings, 1);
}

impl allergens_in(r: Recipe, memo: dict[str, list[str]]) -> list[str] {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    memo[key] = [];
    found: list[str] = [];
    for e in ingredient_uses(r) {
        found = found + ingredient_of(e).allergens;
    }
    for u in recipe_uses(r) {
        found = found + allergens_in(recipe_of(u), memo);
    }
    result = sorted_allergens(found);
    memo[key] = result;
    return result;
}

impl allergen_paths(r: Recipe, allergen: str, memo: dict[str, list[str]]) -> list[list[str]] {
    paths: list[list[str]] = [];
    for e in ingredient_uses(r) {
        i = ingredient_of(e);
        if allergen in i.allergens {
            paths.append([i.name]);
        }
    }
    for u in recipe_uses(r) {
        s = recipe_of(u);
        if allergen in allergens_in(s, memo) {
            for p in allergen_paths(s, allergen, memo) {
                paths.append([s.name] + p);
                if len(paths) >= 24 {
                    return paths;
                }
            }
        }
    }
    return paths;
}

impl allergen_trails(r: Recipe) -> list[AllergenTrail] {
    memo: dict[str, list[str]] = {};
    trails: list[AllergenTrail] = [];
    for a in allergens_in(r, memo) {
        direct = [
            ingredient_of(e).name
            for e in ingredient_uses(r)
            if a in ingredient_of(e).allergens
        ];
        via = [recipe_of(u).name for u in recipe_uses(r) if a in allergens_in(recipe_of(u), memo)];
        paths = [" → ".join(p) for p in allergen_paths(r, a, memo)];
        trails.append(AllergenTrail(allergen=a, ingredients=direct, via=via, paths=paths));
    }
    return trails;
}

impl users_of(r: Recipe) -> list[RecipeLink] {
    direct = {jid(p) for p in [r <-:UsesRecipe:<-]};
    w = r spawn UsedIn(start=jid(r));
    links = [RecipeLink(id=jid(p), name=p.name, direct=jid(p) in direct) for p in w.found];
    return sorted(
        links, key=lambda (l: RecipeLink) -> str { ("0" if l.direct else "1") + l.name.lower() }
    );
}

impl recipe_card(r: Recipe) -> RecipeCard {
    return RecipeCard(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r, {}),
        allergens=allergens_in(r, {}),
        uses=len(ingredient_uses(r)) + len(recipe_uses(r)),
    );
}

impl recipe_detail(r: Recipe) -> RecipeDetail {
    costs: dict[str, float] = {};
    found: dict[str, list[str]] = {};
    lines: list[UseLine] = [];
    for e in ingredient_uses(r) {
        i = ingredient_of(e);
        lines.append(
            UseLine(
                id=jid(e),
                kind="ingredient",
                target_id=jid(i),
                name=i.name,
                qty=e.qty,
                unit=i.unit,
                cost=i.price * e.qty,
                allergens=sorted_allergens(i.allergens),
            ),
        );
    }
    for u in recipe_uses(r) {
        s = recipe_of(u);
        lines.append(
            UseLine(
                id=jid(u),
                kind="recipe",
                target_id=jid(s),
                name=s.name,
                qty=u.servings,
                unit="serving" if u.servings == 1 else "servings",
                cost=serving_cost(s, costs) * u.servings,
                allergens=allergens_in(s, found),
            ),
        );
    }
    total = batch_cost(r, costs);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=lines,
        batch_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergen_trails(r),
        used_in=users_of(r),
    );
}

impl planned_of(e: Planned) -> Recipe {
    return [e -->][?:Recipe][0];
}

impl plan_entry(e: Planned) -> PlanEntry {
    r = planned_of(e);
    return PlanEntry(
        id=jid(e),
        day=e.day,
        recipe_id=jid(r),
        recipe_name=r.name,
        servings=e.servings,
        cost=serving_cost(r, {}) * e.servings,
        allergens=allergens_in(r, {}),
    );
}

impl need(
    r: Recipe,
    batches: float,
    dish: str,
    into: dict[str, float],
    found: dict[str, Ingredient],
    dishes: dict[str, list[str]],
    depth: int,
) {
    if depth > 64 {
        return;
    }
    for e in ingredient_uses(r) {
        i = ingredient_of(e);
        k = jid(i);
        into[k] = into.get(k, 0.0) + e.qty * batches;
        found[k] = i;
        known = dishes.get(k, []);
        if dish not in known {
            dishes[k] = known + [dish];
        }
    }
    for u in recipe_uses(r) {
        s = recipe_of(u);
        need(s, batches * u.servings / max(s.servings, 1), dish, into, found, dishes, depth + 1);
    }
}

impl shop(plans: list[Planned]) -> ShoppingList {
    into: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    dishes: dict[str, list[str]] = {};
    names: set[str] = set();
    for p in plans {
        r = planned_of(p);
        names.add(r.name);
        need(r, p.servings / max(r.servings, 1), r.name, into, found, dishes, 0);
    }
    lines: list[ShopLine] = [];
    for (k, qty) in into.items() {
        i = found[k];
        lines.append(
            ShopLine(
                id=k,
                name=i.name,
                qty=qty,
                unit=i.unit,
                cost=qty * i.price,
                priced=i.price > 0,
                dishes=sorted(dishes.get(k, [])),
            ),
        );
    }
    lines = sorted(lines, key=lambda (l: ShopLine) -> str { l.name.lower() });
    return ShoppingList(
        lines=lines,
        total=sum([l.cost for l in lines]),
        unpriced=len([l for l in lines if not l.priced]),
        dishes=len(names),
    );
}
