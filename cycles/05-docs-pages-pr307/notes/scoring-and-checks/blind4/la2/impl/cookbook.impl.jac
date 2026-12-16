impl list_recipes -> list[RecipeCard] {
    return [recipe_card(r) for r in my_recipes()];
}

impl open_recipe(id: str) -> RecipeDetail | None {
    found = find_recipe(id);
    if found is None {
        return None;
    }
    return recipe_detail(found);
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> Saved {
    problem = recipe_problem(name, servings);
    if problem != "" {
        return Saved(ok=False, message=problem);
    }
    if recipe_named(name) is not None {
        return Saved(ok=False, message=f"You already have a recipe called {name.strip()}.");
    }
    made = root ++> Recipe(name=name.strip(), servings=servings, steps=clean_steps(steps));
    return Saved(ok=True, message=f"Created {made.name}.", id=jid(made));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Saved {
    found = find_recipe(id);
    if found is None {
        return Saved(ok=False, message="That recipe is not yours.");
    }
    problem = recipe_problem(name, servings);
    if problem != "" {
        return Saved(ok=False, message=problem);
    }
    other = recipe_named(name);
    if other is not None and jid(other) != id {
        return Saved(ok=False, message=f"You already have a recipe called {name.strip()}.");
    }
    found.name = name.strip();
    found.servings = servings;
    found.steps = clean_steps(steps);
    return Saved(ok=True, message=f"Saved {found.name}.", id=id);
}

impl delete_recipe(id: str) -> Saved {
    found = find_recipe(id);
    if found is None {
        return Saved(ok=False, message="That recipe is not yours.");
    }
    name = found.name;
    remove(found);
    return Saved(ok=True, message=f"Deleted {name}.");
}

impl add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Saved {
    r = find_recipe(recipe_id);
    if r is None {
        return Saved(ok=False, message="That recipe is not yours.");
    }
    if qty <= 0.0 {
        return Saved(ok=False, message="The quantity must be more than 0.");
    }
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        if i is None {
            return Saved(ok=False, message="That ingredient is not in your larder.");
        }
        existing = [edge r ->:UsesIngredient:-> i];
        if len(existing) > 0 {
            existing[0].qty = float(qty);
            return Saved(
                ok=True, message=f"{r.name} now uses {amount_text(qty)} {i.unit} of {i.name}."
            );
        }
        r +>:UsesIngredient(qty=float(qty)):+> i;
        return Saved(ok=True, message=f"{r.name} uses {amount_text(qty)} {i.unit} of {i.name}.");
    }
    if kind == "recipe" {
        used = find_recipe(target_id);
        if used is None {
            return Saved(ok=False, message="That recipe is not yours.");
        }
        loop = loop_if_used(r, used);
        if len(loop) > 0 {
            return Saved(
                ok=False,
                message=f"{r.name} can't use {used.name}: the recipes would contain themselves. "
                    f"The loop is "
                    + " → ".join(loop)
                    + ".",
                loop=loop,
            );
        }
        links = [edge r ->:UsesRecipe:-> used];
        if len(links) > 0 {
            links[0].servings = float(qty);
            return Saved(
                ok=True,
                message=f"{r.name} now uses {amount_text(qty)} "
                    f"{"serving" if qty == 1.0 else "servings"} of {used.name}.",
            );
        }
        r +>:UsesRecipe(servings=float(qty)):+> used;
        return Saved(
            ok=True,
            message=f"{r.name} uses {amount_text(qty)} {"serving" if qty == 1.0 else "servings"} "
                f"of {used.name}.",
        );
    }
    return Saved(ok=False, message="A recipe uses an ingredient or another recipe.");
}

impl update_use(recipe_id: str, use_id: str, qty: float) -> Saved {
    r = find_recipe(recipe_id);
    if r is None {
        return Saved(ok=False, message="That recipe is not yours.");
    }
    if qty <= 0.0 {
        return Saved(ok=False, message="The quantity must be more than 0.");
    }
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            e.qty = float(qty);
            return Saved(ok=True, message="Quantity changed.");
        }
    }
    for link in [edge r ->:UsesRecipe:->] {
        if jid(link) == use_id {
            link.servings = float(qty);
            return Saved(ok=True, message="Servings changed.");
        }
    }
    return Saved(ok=False, message="That use is not part of this recipe.");
}

impl remove_use(recipe_id: str, use_id: str) -> Saved {
    r = find_recipe(recipe_id);
    if r is None {
        return Saved(ok=False, message="That recipe is not yours.");
    }
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            name = [e -->][0].name;
            del e;
            return Saved(ok=True, message=f"Took {name} out.");
        }
    }
    for link in [edge r ->:UsesRecipe:->] {
        if jid(link) == use_id {
            name = [link -->][0].name;
            del link;
            return Saved(ok=True, message=f"Took {name} out.");
        }
    }
    return Saved(ok=False, message="That use is not part of this recipe.");
}
