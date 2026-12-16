impl ingredients -> list[IngredientView] {
    found = [root --> [?:Ingredient]];
    return [
        view_ingredient(i)
        for i in sorted(found, key=lambda (i: Ingredient) -> str { i.name.lower() })
    ];
}

impl save_ingredient(id: str, name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    problem = ingredient_problem(name, unit, price, allergens);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if ingredient_named(name, except_id=id) is not None {
        return Outcome(
            ok=False, error=f"Your larder already has an ingredient called '{name.strip()}'."
        );
    }
    kept = [a for a in ALLERGENS if a in allergens];
    if id == "" {
        made = root ++> Ingredient(name=name.strip(), unit=unit, price=price, allergens=kept);
        return Outcome(ok=True, id=jid(made));
    }
    i = my_ingredient(id);
    if i is None {
        return Outcome(ok=False, error="That ingredient is not in your larder.");
    }
    i.name = name.strip();
    i.unit = unit;
    i.price = price;
    i.allergens = kept;
    return Outcome(ok=True, id=id);
}

impl delete_ingredient(id: str) -> Outcome {
    i = my_ingredient(id);
    if i is None {
        return Outcome(ok=False, error="That ingredient is not in your larder.");
    }
    users = sorted([r.name for r in [i <-:UsesIngredient:<-]]);
    if len(users) > 0 {
        return Outcome(
            ok=False,
            error=f"{i.name} is used in {', '.join(users)}. Take it out of those recipes first.",
        );
    }
    remove(i);
    return Outcome(ok=True, id=id);
}

impl recipes -> list[RecipeSummary] {
    found = [root --> [?:Recipe]];
    return [summarize(r) for r in sorted(found, key=lambda (r: Recipe) -> str { r.name.lower() })];
}

impl recipe_detail(id: str) -> RecipeDetail | None {
    r = my_recipe(id);
    if r is None {
        return None;
    }
    return detail(r);
}

impl save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    problem = recipe_problem(name, servings, steps);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if recipe_named(name, except_id=id) is not None {
        return Outcome(ok=False, error=f"You already have a recipe called '{name.strip()}'.");
    }
    kept = [s.strip() for s in steps if s.strip() != ""];
    if id == "" {
        made = root ++> Recipe(name=name.strip(), servings=servings, steps=kept);
        return Outcome(ok=True, id=jid(made));
    }
    r = my_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    r.name = name.strip();
    r.servings = servings;
    r.steps = kept;
    return Outcome(ok=True, id=id);
}

impl delete_recipe(id: str) -> Outcome {
    r = my_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    planned = [m.day for m in [r <-:Cooks:<-]];
    if len(planned) > 0 {
        return Outcome(
            ok=False,
            error=f"{r.name} is on your week plan ({', '.join(planned)}). Take it off the plan "
                f"first.",
        );
    }
    users = sorted([u.name for u in [r <-:UsesRecipe:<-]]);
    if len(users) > 0 {
        return Outcome(
            ok=False,
            error=f"{r.name} is used in {', '.join(users)}. Take it out of those recipes first.",
        );
    }
    remove(r);
    return Outcome(ok=True, id=id);
}

impl add_use(recipe_id: str, target_id: str, quantity: float) -> Outcome {
    r = my_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    if quantity <= 0 {
        return Outcome(ok=False, error="The quantity must be more than zero.");
    }
    i = my_ingredient(target_id);
    if i is not None {
        if i in [r ->:UsesIngredient:->] {
            return Outcome(
                ok=False, error=f"{r.name} already uses {i.name}: change its quantity instead."
            );
        }
        made = r +>:UsesIngredient(quantity=quantity):+> i;
        return Outcome(ok=True, id=jid(made));
    }
    sub = my_recipe(target_id);
    if sub is None {
        return Outcome(ok=False, error="Pick an ingredient or a recipe of yours.");
    }
    loop = loop_through(r, sub);
    if len(loop) > 0 {
        if len(loop) == 2 {
            return Outcome(ok=False, error=f"{r.name} can't use itself.");
        }
        return Outcome(
            ok=False,
            error=f"{r.name} can't use {sub.name}: that would make a loop, {' → '.join(loop)}.",
        );
    }
    if sub in [r ->:UsesRecipe:->] {
        return Outcome(
            ok=False, error=f"{r.name} already uses {sub.name}: change its servings instead."
        );
    }
    r +>:UsesRecipe(servings=quantity):+> sub;
    return Outcome(ok=True, id=jid(sub));
}

impl change_use(recipe_id: str, use_id: str, quantity: float) -> Outcome {
    r = my_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    if quantity <= 0 {
        return Outcome(ok=False, error="The quantity must be more than zero.");
    }
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            e.quantity = quantity;
            return Outcome(ok=True, id=use_id);
        }
    }
    for link in [edge r ->:UsesRecipe:->] {
        if jid(link) == use_id {
            link.servings = quantity;
            return Outcome(ok=True, id=use_id);
        }
    }
    return Outcome(ok=False, error="That use is not in this recipe any more.");
}

impl remove_use(recipe_id: str, use_id: str) -> Outcome {
    r = my_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    for e in [edge r ->:UsesIngredient:->] {
        if jid(e) == use_id {
            del e;
            return Outcome(ok=True, id=use_id);
        }
    }
    for link in [edge r ->:UsesRecipe:->] {
        if jid(link) == use_id {
            del link;
            return Outcome(ok=True, id=use_id);
        }
    }
    return Outcome(ok=False, error="That use is not in this recipe any more.");
}
