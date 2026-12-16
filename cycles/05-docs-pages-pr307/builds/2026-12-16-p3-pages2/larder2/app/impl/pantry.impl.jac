impl list_ingredients -> list[IngredientInfo] {
    return [ingredient_info(i) for i in my_ingredients()];
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Saved {
    problem = ingredient_problem(name, unit, price, allergens);
    if problem != "" {
        return Saved(ok=False, message=problem);
    }
    if ingredient_named(name) is not None {
        return Saved(ok=False, message=f"Your larder already has {name.strip()}.");
    }
    made = root ++> Ingredient(
        name=name.strip(), unit=unit, price=float(price), allergens=clean_allergens(allergens)
    );
    return Saved(ok=True, message=f"Added {made.name}.", id=jid(made));
}

impl update_ingredient(id: str, name: str, unit: str, price: float, allergens: list[str]) -> Saved {
    found = find_ingredient(id);
    if found is None {
        return Saved(ok=False, message="That ingredient is not in your larder.");
    }
    problem = ingredient_problem(name, unit, price, allergens);
    if problem != "" {
        return Saved(ok=False, message=problem);
    }
    other = ingredient_named(name);
    if other is not None and jid(other) != id {
        return Saved(ok=False, message=f"Your larder already has {name.strip()}.");
    }
    found.name = name.strip();
    found.unit = unit;
    found.price = float(price);
    found.allergens = clean_allergens(allergens);
    return Saved(ok=True, message=f"Saved {found.name}.", id=id);
}

impl delete_ingredient(id: str) -> Saved {
    found = find_ingredient(id);
    if found is None {
        return Saved(ok=False, message="That ingredient is not in your larder.");
    }
    name = found.name;
    remove(found);
    return Saved(ok=True, message=f"Removed {name}.");
}
