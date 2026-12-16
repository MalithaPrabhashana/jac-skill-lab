impl clean_steps(steps: list[str]) -> list[str] {
    return [" ".join(s.split()) for s in steps if s.strip() != ""];
}

impl checked_recipe(name: str, servings: int, keep: str) -> str {
    clean = clean_name(name, "recipe");
    if servings < 1 or servings > 1000 {
        raise RemoteRejected(detail="A recipe makes between 1 and 1000 servings.");
    }
    for other in [root --> [?:Recipe]] {
        if jid(other) != keep and other.name.lower() == clean.lower() {
            raise RemoteRejected(detail=f"You already have a recipe called {other.name}.");
        }
    }
    return clean;
}

impl summary(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r),
        allergens=deep_allergens(r),
        uses=len(ingredient_uses(r)) + len(recipe_uses(r)),
    );
}

impl detail(r: Recipe) -> RecipeDetail {
    uses: list[UseView] = [];
    for u in ingredient_uses(r) {
        uses.append(
            UseView(
                id=jid(u.link),
                kind="ingredient",
                target_id=jid(u.item),
                name=u.item.name,
                qty=u.link.qty,
                unit=u.item.unit,
                cost=u.link.qty * u.item.price,
                allergens=[a for a in ALLERGENS if a in u.item.allergens],
            ),
        );
    }
    for ru in recipe_uses(r) {
        uses.append(
            UseView(
                id=jid(ru.link),
                kind="recipe",
                target_id=jid(ru.item),
                name=ru.item.name,
                qty=ru.link.servings,
                unit="servings",
                cost=ru.link.servings * serving_cost(ru.item),
                allergens=deep_allergens(ru.item),
            ),
        );
    }
    total = batch_cost(r);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergen_paths(r),
        used_in=users_of(r),
    );
}

impl list_recipes -> list[RecipeSummary] {
    found = sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
    return [summary(r) for r in found];
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> str {
    clean = checked_recipe(name, servings, "");
    made = root ++> Recipe(name=clean, servings=servings, steps=clean_steps(steps));
    return jid(made);
}

impl get_recipe(id: str) -> RecipeDetail {
    return detail(my_recipe(id));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = my_recipe(id);
    clean = checked_recipe(name, servings, id);
    r.name = clean;
    r.servings = servings;
    r.steps = clean_steps(steps);
    return detail(r);
}

impl delete_recipe(id: str) {
    r = my_recipe(id);
    del r;
}

impl add_use(id: str, target: str, qty: float) -> RecipeDetail {
    r = my_recipe(id);
    if not (qty > 0) {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    if is_ingredient(target) {
        item = my_ingredient(target);
        if item in [r ->:UsesIngredient:->] {
            raise RemoteRejected(
                detail=f"{r.name} already uses {item.name}: change its quantity instead."
            );
        }
        r +>:UsesIngredient(qty=qty):+> item;
    } elif is_recipe(target) {
        sub = my_recipe(target);
        if sub in [r ->:UsesRecipe:->] {
            raise RemoteRejected(
                detail=f"{r.name} already uses {sub.name}: change its servings instead."
            );
        }
        loop = loop_through(r, sub);
        if len(loop) > 0 {
            if len(loop) == 2 {
                raise RemoteRejected(detail=f"{r.name} can't use itself.");
            }
            raise RemoteRejected(
                detail=f"{r.name} can't use {sub.name}: {sub.name} already contains {r.name}, so "
                    f"{r.name} would contain itself. The loop is "
                    + " → ".join(loop)
                    + ".",
            );
        }
        r +>:UsesRecipe(servings=qty):+> sub;
    } else {
        raise RemoteRejected(detail="Pick an ingredient or a recipe to use.");
    }
    return detail(r);
}

impl change_use(id: str, use: str, qty: float) -> RecipeDetail {
    r = my_recipe(id);
    if not (qty > 0) {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    for u in ingredient_uses(r) {
        if jid(u.link) == use {
            u.link.qty = qty;
            return detail(r);
        }
    }
    for ru in recipe_uses(r) {
        if jid(ru.link) == use {
            ru.link.servings = qty;
            return detail(r);
        }
    }
    raise RemoteRejected(detail="That use is not part of this recipe.");
}

impl remove_use(id: str, use: str) -> RecipeDetail {
    r = my_recipe(id);
    for u in ingredient_uses(r) {
        if jid(u.link) == use {
            r del ->:UsesIngredient:-> u.item;
            return detail(r);
        }
    }
    for ru in recipe_uses(r) {
        if jid(ru.link) == use {
            r del ->:UsesRecipe:-> ru.item;
            return detail(r);
        }
    }
    raise RemoteRejected(detail="That use is not part of this recipe.");
}
