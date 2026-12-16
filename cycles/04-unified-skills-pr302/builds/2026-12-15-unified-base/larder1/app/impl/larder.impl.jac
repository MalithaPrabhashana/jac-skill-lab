impl clean_name(text: str) -> str {
    return " ".join(text.split());
}

impl find_ingredient(id: str) -> Ingredient {
    for ing in [root --> [?:Ingredient]] {
        if jid(ing) == id {
            return ing;
        }
    }
    raise RemoteRejected(detail="That ingredient is not in your larder.");
}

impl ingredient_view(ing: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(ing),
        name=ing.name,
        unit=ing.unit,
        price=ing.price,
        allergens=ing.allergens,
        used_by=len([ing <-:UsesIngredient:<-]),
    );
}

impl list_ingredients -> list[IngredientView] {
    found = [ingredient_view(ing) for ing in [root --> [?:Ingredient]]];
    return sorted(found, key=lambda (v: IngredientView) -> str { v.name.lower() });
}

impl save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView {
    title = clean_name(name);
    if title == "" {
        raise RemoteRejected(detail="Give the ingredient a name.");
    }
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit must be g, ml or piece.");
    }
    if price < 0.0 {
        raise RemoteRejected(detail="The price can't be negative.");
    }
    for a in allergens {
        if a not in ALLERGENS {
            raise RemoteRejected(detail=f"'{a}' is not an allergen Larder knows.");
        }
    }
    picked = [a for a in ALLERGENS if a in allergens];
    for other in [root --> [?:Ingredient]] {
        if other.name.lower() == title.lower() and jid(other) != id {
            raise RemoteRejected(detail=f"Your larder already has {other.name}.");
        }
    }
    if id == "" {
        made = Ingredient(name=title, unit=unit, price=price, allergens=picked);
        root ++> made;
        return ingredient_view(made);
    }
    ing = find_ingredient(id);
    ing.name = title;
    ing.unit = unit;
    ing.price = price;
    ing.allergens = picked;
    return ingredient_view(ing);
}

impl delete_ingredient(id: str) -> bool {
    ing = find_ingredient(id);
    users = sorted([r.name for r in [ing <-:UsesIngredient:<-]]);
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{ing.name} is used by {', '.join(users)}. Remove it from those recipes first."
        );
    }
    del ing;
    return True;
}

impl UsedIn.climb with Recipe entry {
    key = jid(here);
    below = self.trail.get(key, [here.name]);
    if key not in self.trail {
        self.trail[key] = below;
    }
    fresh: list[Recipe] = [];
    for parent in [here <-:UsesRecipe:<-] {
        pk = jid(parent);
        if pk not in self.trail {
            self.trail[pk] = [parent.name] + below;
            self.found.append(parent);
            fresh.append(parent);
        }
    }
    visit fresh;
}

impl find_recipe(id: str) -> Recipe {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe is not in your larder.");
}

impl used_in_paths(r: Recipe) -> UsedIn {
    return r spawn UsedIn();
}

impl expand(r: Recipe, factor: float, totals: dict[str, float], seen: list[str]) {
    key = jid(r);
    if key in seen {
        return;
    }
    inner = seen + [key];
    for e in [edge r ->:UsesIngredient:->] {
        ing = [e -->][0];
        ik = jid(ing);
        totals[ik] = totals.get(ik, 0.0) + e.qty * factor;
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = [link -->][0];
        expand(sub, factor * link.qty / max(sub.servings, 1), totals, inner);
    }
}

impl cost_of(r: Recipe, servings: float) -> float {
    totals: dict[str, float] = {};
    expand(r, servings / max(r.servings, 1), totals, []);
    total = 0.0;
    for ing in [root --> [?:Ingredient]] {
        total += totals.get(jid(ing), 0.0) * ing.price;
    }
    return total;
}

impl collect_paths(r: Recipe, trail: list[str], found: dict[str, list[list[str]]], depth: int) {
    if depth > 40 {
        return;
    }
    for ing in [r ->:UsesIngredient:->] {
        for a in ing.allergens {
            if a not in found {
                found[a] = [];
            }
            if len(found[a]) < 25 {
                found[a].append(trail + [ing.name]);
            }
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        if sub.name not in trail {
            collect_paths(sub, trail + [sub.name], found, depth + 1);
        }
    }
}

impl allergens_of(r: Recipe) -> list[AllergenView] {
    found: dict[str, list[list[str]]] = {};
    collect_paths(r, [], found, 0);
    views: list[AllergenView] = [];
    for a in ALLERGENS {
        if a in found {
            chains = found[a];
            direct: list[str] = [];
            via: list[str] = [];
            for chain in chains {
                if len(chain) == 1 {
                    if chain[0] not in direct {
                        direct.append(chain[0]);
                    }
                } elif chain[0] not in via {
                    via.append(chain[0]);
                }
            }
            views.append(
                AllergenView(
                    name=a, direct=direct, via=via, paths=[" → ".join(chain) for chain in chains]
                ),
            );
        }
    }
    return views;
}

impl recipe_summary(r: Recipe) -> RecipeSummary {
    uses = len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]);
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=cost_of(r, 1.0),
        allergens=[v.name for v in allergens_of(r)],
        uses=uses,
        used_in=len(used_in_paths(r).found),
    );
}

impl recipe_detail(r: Recipe) -> RecipeDetail {
    uses: list[UseView] = [];
    for e in [edge r ->:UsesIngredient:->] {
        ing = [e -->][0];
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
    for link in [edge r ->:UsesRecipe:->] {
        sub = [link -->][0];
        uses.append(
            UseView(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                qty=link.qty,
                unit="servings" if link.qty != 1.0 else "serving",
                cost=cost_of(sub, link.qty),
                allergens=[v.name for v in allergens_of(sub)],
            ),
        );
    }
    total = cost_of(r, float(r.servings));
    walk = used_in_paths(r);
    used_in: list[UsedInView] = [];
    for parent in walk.found {
        chain = walk.trail[jid(parent)];
        used_in.append(
            UsedInView(
                id=jid(parent), name=parent.name, direct=len(chain) == 2, path=" → ".join(chain)
            ),
        );
    }
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergens_of(r),
        used_in=used_in,
    );
}

impl check_servings(servings: int) {
    if servings < 1 or servings > 1000 {
        raise RemoteRejected(detail="Servings must be a whole number from 1 to 1000.");
    }
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl list_recipes -> list[RecipeSummary] {
    found = [recipe_summary(r) for r in [root --> [?:Recipe]]];
    return sorted(found, key=lambda (v: RecipeSummary) -> str { v.name.lower() });
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary {
    title = clean_name(name);
    if title == "" {
        raise RemoteRejected(detail="Give the recipe a name.");
    }
    check_servings(servings);
    for other in [root --> [?:Recipe]] {
        if other.name.lower() == title.lower() {
            raise RemoteRejected(detail=f"You already have a recipe called {other.name}.");
        }
    }
    made = Recipe(name=title, servings=servings, steps=clean_steps(steps));
    root ++> made;
    return recipe_summary(made);
}

impl get_recipe(id: str) -> RecipeDetail {
    return recipe_detail(find_recipe(id));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = find_recipe(id);
    title = clean_name(name);
    if title == "" {
        raise RemoteRejected(detail="Give the recipe a name.");
    }
    check_servings(servings);
    for other in [root --> [?:Recipe]] {
        if other.name.lower() == title.lower() and jid(other) != id {
            raise RemoteRejected(detail=f"You already have a recipe called {other.name}.");
        }
    }
    r.name = title;
    r.servings = servings;
    r.steps = clean_steps(steps);
    return recipe_detail(r);
}

impl delete_recipe(id: str) -> bool {
    r = find_recipe(id);
    users = sorted([p.name for p in [r <-:UsesRecipe:<-]]);
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{r.name} is used by {', '.join(users)}. Remove it from those recipes first."
        );
    }
    for meal in [r <-:Plans:<-] {
        del meal;
    }
    del r;
    return True;
}

impl set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail {
    r = find_recipe(recipe_id);
    if qty <= 0.0 or qty != qty {
        raise RemoteRejected(detail="The quantity must be more than zero.");
    }
    if kind == "ingredient" {
        ing = find_ingredient(target_id);
        found = [edge r ->:UsesIngredient:->];
        for e in found {
            if jid([e -->][0]) == target_id {
                e.qty = qty;
                return recipe_detail(r);
            }
        }
        r +>:UsesIngredient(qty=qty):+> ing;
        return recipe_detail(r);
    }
    if kind != "recipe" {
        raise RemoteRejected(detail="A recipe uses an ingredient or another recipe.");
    }
    sub = find_recipe(target_id);
    if jid(sub) == jid(r) {
        raise RemoteRejected(
            detail=f"{r.name} can't use itself: that would make a loop ({r.name} → {r.name})."
        );
    }
    walk = used_in_paths(r);
    if target_id in walk.trail {
        loop = [r.name] + walk.trail[target_id];
        raise RemoteRejected(
            detail=f"{r.name} can't use {sub.name}: {sub.name} already uses {r.name}, so they "
                f"would form a loop: {' → '.join(loop)}.",
        );
    }
    for link in [edge r ->:UsesRecipe:->] {
        if jid([link -->][0]) == target_id {
            link.qty = qty;
            return recipe_detail(r);
        }
    }
    r +>:UsesRecipe(qty=qty):+> sub;
    return recipe_detail(r);
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail {
    r = find_recipe(recipe_id);
    if kind == "ingredient" {
        ing = find_ingredient(target_id);
        r del ->:UsesIngredient:-> ing;
    } else {
        sub = find_recipe(target_id);
        r del ->:UsesRecipe:-> sub;
    }
    return recipe_detail(r);
}

impl save_draft(draft: RecipeDraft) -> RecipeSummary {
    title = clean_name(draft.name);
    if title == "" {
        raise RemoteRejected(detail="Give the recipe a name.");
    }
    check_servings(draft.servings);
    for other in [root --> [?:Recipe]] {
        if other.name.lower() == title.lower() {
            raise RemoteRejected(
                detail=f"You already have a recipe called {other.name}. Rename this one."
            );
        }
    }
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="The recipe needs at least one ingredient.");
    }
    stock: dict[str, Ingredient] = {};
    for ing in [root --> [?:Ingredient]] {
        stock[ing.name.lower()] = ing;
    }
    picked: list[Ingredient] = [];
    amounts: list[float] = [];
    for it in draft.items {
        if it.qty <= 0.0 or it.qty != it.qty {
            raise RemoteRejected(
                detail=f"Give {it.name or 'every ingredient'} a quantity above zero."
            );
        }
        ing: Ingredient | None = None;
        if it.match_id != "" {
            ing = find_ingredient(it.match_id);
        } else {
            name = clean_name(it.name);
            if name == "" {
                raise RemoteRejected(detail="Every new ingredient needs a name.");
            }
            ing = stock.get(name.lower(), None);
            if ing is None {
                if it.unit not in UNITS {
                    raise RemoteRejected(detail=f"{name}: the unit must be g, ml or piece.");
                }
                if it.price < 0.0 {
                    raise RemoteRejected(detail=f"{name}: the price can't be negative.");
                }
                made = Ingredient(
                    name=name,
                    unit=it.unit,
                    price=it.price,
                    allergens=[a for a in ALLERGENS if a in it.allergens],
                );
                root ++> made;
                stock[name.lower()] = made;
                ing = made;
            }
        }
        if ing is not None {
            at = -1;
            for (n, seen) in enumerate(picked) {
                if seen is ing {
                    at = n;
                }
            }
            if at >= 0 {
                amounts[at] = amounts[at] + it.qty;
            } else {
                picked.append(ing);
                amounts.append(it.qty);
            }
        }
    }
    made_recipe = Recipe(name=title, servings=draft.servings, steps=clean_steps(draft.steps));
    root ++> made_recipe;
    for (n, ing) in enumerate(picked) {
        made_recipe +>:UsesIngredient(qty=amounts[n]):+> ing;
    }
    return recipe_summary(made_recipe);
}

impl plan_view(meal: PlanEntry) -> PlanView | None {
    found = [meal ->:Plans:->];
    if len(found) == 0 {
        return None;
    }
    r = found[0];
    return PlanView(
        id=jid(meal),
        day=meal.day,
        recipe_id=jid(r),
        recipe_name=r.name,
        servings=meal.servings,
        cost=cost_of(r, float(meal.servings)),
    );
}

impl plan_views -> list[PlanView] {
    views: list[PlanView] = [];
    for wanted in DAYS {
        for meal in [root --> [?:PlanEntry, day == wanted]] {
            v = plan_view(meal);
            if v is not None {
                views.append(v);
            }
        }
    }
    return views;
}

impl get_plan -> list[PlanView] {
    return plan_views();
}

impl add_to_plan(day: str, recipe_id: str, servings: int) -> list[PlanView] {
    if day not in DAYS {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    check_servings(servings);
    r = find_recipe(recipe_id);
    meal = PlanEntry(day=day, servings=servings);
    root ++> meal;
    meal +>:Plans:+> r;
    return plan_views();
}

impl set_plan_servings(id: str, servings: int) -> list[PlanView] {
    check_servings(servings);
    for meal in [root --> [?:PlanEntry]] {
        if jid(meal) == id {
            meal.servings = servings;
            return plan_views();
        }
    }
    raise RemoteRejected(detail="That meal is not in your plan.");
}

impl remove_from_plan(id: str) -> list[PlanView] {
    for meal in [root --> [?:PlanEntry]] {
        if jid(meal) == id {
            del meal;
            return plan_views();
        }
    }
    raise RemoteRejected(detail="That meal is not in your plan.");
}

impl clear_plan -> list[PlanView] {
    for meal in [root --> [?:PlanEntry]] {
        del meal;
    }
    return [];
}

impl shopping_list -> ShoppingList {
    totals: dict[str, float] = {};
    users: dict[str, list[str]] = {};
    meals = 0;
    for meal in [root --> [?:PlanEntry]] {
        found = [meal ->:Plans:->];
        if len(found) == 0 {
            continue;
        }
        r = found[0];
        meals += 1;
        mine: dict[str, float] = {};
        expand(r, float(meal.servings) / max(r.servings, 1), mine, []);
        for (k, q) in mine.items() {
            totals[k] = totals.get(k, 0.0) + q;
            if k not in users {
                users[k] = [];
            }
            if r.name not in users[k] {
                users[k].append(r.name);
            }
        }
    }
    items: list[ShopItem] = [];
    total = 0.0;
    for ing in [root --> [?:Ingredient]] {
        k = jid(ing);
        if k in totals {
            cost = totals[k] * ing.price;
            total += cost;
            items.append(
                ShopItem(
                    id=k,
                    name=ing.name,
                    qty=totals[k],
                    unit=ing.unit,
                    cost=cost,
                    recipes=sorted(users[k]),
                ),
            );
        }
    }
    items = sorted(items, key=lambda (v: ShopItem) -> str { v.name.lower() });
    return ShoppingList(items=items, total=total, meals=meals);
}
