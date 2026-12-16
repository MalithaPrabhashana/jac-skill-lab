impl list_ingredients -> list[IngredientInfo] {
    return [ingredient_info(i) for i in my_ingredients()];
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    problem = ingredient_problem(name, unit, price, allergens, "");
    if problem != "" {
        return refused(problem);
    }
    made = root ++> Ingredient(
        name=name.strip(), unit=unit, price=price, allergens=clean_allergens(allergens)
    );
    return done(jid(made), f"Added {name.strip()}.");
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome {
    found = find_ingredient(id);
    if found is None {
        return refused("That ingredient is not in your larder.");
    }
    problem = ingredient_problem(name, unit, price, allergens, id);
    if problem != "" {
        return refused(problem);
    }
    found.name = name.strip();
    found.unit = unit;
    found.price = price;
    found.allergens = clean_allergens(allergens);
    return done(id, f"Saved {found.name}.");
}

impl delete_ingredient(id: str) -> Outcome {
    found = find_ingredient(id);
    if found is None {
        return refused("That ingredient is not in your larder.");
    }
    users = sorted([r.name for r in [found <-:UsesIngredient:<-]]);
    if len(users) > 0 {
        return refused(
            f"{found.name} is used by " + ", ".join(users) + ". Remove it from those recipes first."
        );
    }
    called = found.name;
    del found;
    return done("", f"Removed {called}.");
}

impl list_recipes -> list[RecipeInfo] {
    return [recipe_info(r) for r in my_recipes()];
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> Outcome {
    problem = recipe_problem(name, servings, "");
    if problem != "" {
        return refused(problem);
    }
    made = root ++> Recipe(name=name.strip(), servings=servings, steps=clean_steps(steps));
    return done(jid(made), f"Created {made.name}.");
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    found = find_recipe(id);
    if found is None {
        return refused("That recipe is not one of yours.");
    }
    problem = recipe_problem(name, servings, id);
    if problem != "" {
        return refused(problem);
    }
    found.name = name.strip();
    found.servings = servings;
    found.steps = clean_steps(steps);
    return done(id, f"Saved {found.name}.");
}

impl delete_recipe(id: str) -> Outcome {
    found = find_recipe(id);
    if found is None {
        return refused("That recipe is not one of yours.");
    }
    users = sorted([p.name for p in [found <-:UsesRecipe:<-]]);
    if len(users) > 0 {
        return refused(
            f"{found.name} is used by " + ", ".join(users) + ". Remove it from those recipes first."
        );
    }
    called = found.name;
    planned = [p for p in [found <-:Cooks:<-]];
    for p in planned {
        del p;
    }
    del found;
    if len(planned) > 0 {
        return done("", f"Deleted {called}, and took it off your week plan.");
    }
    return done("", f"Deleted {called}.");
}

impl recipe_detail(id: str) -> RecipeDetail | None {
    found = find_recipe(id);
    if found is None {
        return None;
    }
    return recipe_detail_of(found);
}

impl put_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome {
    parent = find_recipe(recipe_id);
    if parent is None {
        return refused("That recipe is not one of yours.");
    }
    if qty <= 0.0 or qty > 1000000.0 {
        return refused("The quantity must be more than 0.");
    }
    if kind == "ingredient" {
        item = find_ingredient(target_id);
        if item is None {
            return refused("That ingredient is not in your larder.");
        }
        for u in ingredient_uses(parent) {
            if jid(u.item) == target_id {
                u.link.qty = qty;
                return done(
                    recipe_id, f"{parent.name} now uses {amount(qty)} {item.unit} of {item.name}."
                );
            }
        }
        parent +>:UsesIngredient(qty=qty):+> item;
        return done(recipe_id, f"{parent.name} now uses {amount(qty)} {item.unit} of {item.name}.");
    }
    if kind == "recipe" {
        sub = find_recipe(target_id);
        if sub is None {
            return refused("That recipe is not one of yours.");
        }
        servings_word = "serving" if qty == 1.0 else "servings";
        for s in recipe_uses(parent) {
            if jid(s.item) == target_id {
                s.link.qty = qty;
                return done(
                    recipe_id,
                    f"{parent.name} now uses {amount(qty)} {servings_word} of {sub.name}.",
                );
            }
        }
        cycle = loop_through(parent, sub);
        if len(cycle) > 0 {
            if len(cycle) == 2 {
                return refused(f"{parent.name} can't use itself.", cycle);
            }
            return refused(
                f"{parent.name} can't use {sub.name}: {sub.name} already contains {parent.name}, "
                f"so {parent.name} would contain itself.",
                cycle,
            );
        }
        parent +>:UsesRecipe(qty=qty):+> sub;
        return done(
            recipe_id, f"{parent.name} now uses {amount(qty)} {servings_word} of {sub.name}."
        );
    }
    return refused("A use is an ingredient or a recipe.");
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome {
    parent = find_recipe(recipe_id);
    if parent is None {
        return refused("That recipe is not one of yours.");
    }
    if kind == "ingredient" {
        for u in ingredient_uses(parent) {
            if jid(u.item) == target_id {
                parent del ->:UsesIngredient:-> u.item;
                return done(recipe_id, f"Removed {u.item.name}.");
            }
        }
    } elif kind == "recipe" {
        for s in recipe_uses(parent) {
            if jid(s.item) == target_id {
                parent del ->:UsesRecipe:-> s.item;
                return done(recipe_id, f"Removed {s.item.name}.");
            }
        }
    }
    return refused("That recipe doesn't use it.");
}
