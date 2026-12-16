impl list_ingredients -> list[IngredientInfo] {
    return [ingredient_info(i) for i in my_ingredients()];
}

impl save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo {
    problem = ingredient_problem(name, unit, price);
    if problem != "" {
        raise RemoteRejected(detail=problem);
    }
    clash = ingredient_named(name, skip_id=id);
    if clash is not None {
        raise RemoteRejected(detail=f"You already have an ingredient called {clash.name}.");
    }
    kept = clean_allergens(allergens);
    if id == "" {
        made = root ++> Ingredient(name=name.strip(), unit=unit, price=price, allergens=kept);
        return ingredient_info(made);
    }
    found = my_ingredient(id);
    if found is None {
        raise RemoteRejected(detail="That ingredient isn't in your larder.");
    }
    found.name = name.strip();
    found.unit = unit;
    found.price = price;
    found.allergens = kept;
    return ingredient_info(found);
}

impl delete_ingredient(id: str) -> bool {
    found = my_ingredient(id);
    if found is None {
        raise RemoteRejected(detail="That ingredient isn't in your larder.");
    }
    users = sorted([r.name for r in [found <-:UsesIngredient:<-]]);
    if users {
        raise RemoteRejected(
            detail=f"{found.name} is used by {', '.join(users)}. Remove it from those recipes "
                f"first.",
        );
    }
    remove(found);
    return True;
}

impl owned_recipe(id: str) -> Recipe {
    found = my_recipe(id);
    if found is None {
        raise RemoteRejected(detail="That recipe isn't one of yours.");
    }
    return found;
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl list_recipes -> list[RecipeSummary] {
    return [recipe_summary(r) for r in my_recipes()];
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary {
    problem = recipe_problem(name, servings);
    if problem != "" {
        raise RemoteRejected(detail=problem);
    }
    clash = recipe_named(name);
    if clash is not None {
        raise RemoteRejected(detail=f"You already have a recipe called {clash.name}.");
    }
    made = root ++> Recipe(name=name.strip(), servings=servings, steps=clean_steps(steps));
    return recipe_summary(made);
}

impl get_recipe(id: str) -> RecipeDetail {
    return recipe_detail(owned_recipe(id));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = owned_recipe(id);
    problem = recipe_problem(name, servings);
    if problem != "" {
        raise RemoteRejected(detail=problem);
    }
    clash = recipe_named(name, skip_id=id);
    if clash is not None {
        raise RemoteRejected(detail=f"You already have a recipe called {clash.name}.");
    }
    r.name = name.strip();
    r.servings = servings;
    r.steps = clean_steps(steps);
    return recipe_detail(r);
}

impl delete_recipe(id: str) -> bool {
    r = owned_recipe(id);
    users = sorted([u.name for u in [r <-:UsesRecipe:<-]]);
    if users {
        raise RemoteRejected(
            detail=f"{r.name} is used by {', '.join(users)}. Remove it from those recipes first."
        );
    }
    for planned in [r <-:Plans:<-] {
        remove(planned);
    }
    remove(r);
    return True;
}

impl add_use(recipe_id: str, kind: str, target_id: str, quantity: float) -> RecipeDetail {
    r = owned_recipe(recipe_id);
    if quantity <= 0.0 {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    if kind == "ingredient" {
        ing = my_ingredient(target_id);
        if ing is None {
            raise RemoteRejected(detail="That ingredient isn't in your larder.");
        }
        existing = [edge r ->:UsesIngredient:-> ing];
        if existing {
            existing[0].quantity = existing[0].quantity + quantity;
        } else {
            r +>:UsesIngredient(quantity=quantity):+> ing;
        }
        return recipe_detail(r);
    }
    if kind == "recipe" {
        sub = my_recipe(target_id);
        if sub is None {
            raise RemoteRejected(detail="That recipe isn't one of yours.");
        }
        loop = loop_path(r, sub);
        if loop {
            if len(loop) == 2 {
                raise RemoteRejected(
                    detail=f"A recipe can't use itself: {r.name} would contain {r.name}."
                );
            }
            raise RemoteRejected(
                detail=f"That would make a loop: {' → '.join(loop)}. A recipe can't contain itself."
            );
        }
        linked = [edge r ->:UsesRecipe:-> sub];
        if linked {
            linked[0].quantity = linked[0].quantity + quantity;
        } else {
            r +>:UsesRecipe(quantity=quantity):+> sub;
        }
        return recipe_detail(r);
    }
    raise RemoteRejected(detail="A recipe uses an ingredient or another recipe.");
}

impl update_use(recipe_id: str, edge_id: str, quantity: float) -> RecipeDetail {
    r = owned_recipe(recipe_id);
    if quantity <= 0.0 {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    for use in [edge r ->:UsesIngredient:->] {
        if jid(use) == edge_id {
            use.quantity = quantity;
            return recipe_detail(r);
        }
    }
    for link in [edge r ->:UsesRecipe:->] {
        if jid(link) == edge_id {
            link.quantity = quantity;
            return recipe_detail(r);
        }
    }
    raise RemoteRejected(detail="That recipe doesn't use it any more.");
}

impl remove_use(recipe_id: str, edge_id: str) -> RecipeDetail {
    r = owned_recipe(recipe_id);
    for use in [edge r ->:UsesIngredient:->] {
        if jid(use) == edge_id {
            r del ->:UsesIngredient:-> ingredient_of(use);
            return recipe_detail(r);
        }
    }
    for link in [edge r ->:UsesRecipe:->] {
        if jid(link) == edge_id {
            r del ->:UsesRecipe:-> recipe_of(link);
            return recipe_detail(r);
        }
    }
    raise RemoteRejected(detail="That recipe doesn't use it any more.");
}
