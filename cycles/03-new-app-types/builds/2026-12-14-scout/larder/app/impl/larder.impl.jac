impl info_of(ing: Ingredient) -> IngredientInfo {
    return IngredientInfo(
        id=jid(ing),
        name=ing.name,
        unit=ing.unit,
        price=ing.price,
        allergens=ing.allergens,
        used_in=sorted([r.name for r in [ing <-:UsesIngredient:<-]]),
    );
}

impl list_ingredients -> list[IngredientInfo] {
    found = [info_of(ing) for ing in [root --> [?:Ingredient]]];
    return sorted(found, key=lambda (i: IngredientInfo) -> str { i.name.lower() });
}

impl save_ingredient(id: str, name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    title = clean_name(name);
    if title == "" {
        return Outcome(ok=False, message="Give the ingredient a name.");
    }
    if unit not in UNITS {
        return Outcome(ok=False, message="The unit must be g, ml or piece.");
    }
    if price < 0 {
        return Outcome(ok=False, message="The price can't be negative.");
    }
    same = ingredient_named(title);
    if same is not None and jid(same) != id {
        return Outcome(ok=False, message=f"There is already an ingredient called {same.name}.");
    }
    if id == "" {
        made = root ++> Ingredient(
            name=title, unit=unit, price=price, allergens=clean_allergens(allergens)
        );
        return Outcome(ok=True, message=f"Added {title}.", id=jid(made));
    }
    ing = find_ingredient(id);
    if ing is None {
        return Outcome(ok=False, message="That ingredient is not in your larder.");
    }
    users = sorted([r.name for r in [ing <-:UsesIngredient:<-]]);
    if unit != ing.unit and len(users) > 0 {
        return Outcome(
            ok=False,
            message=f"{ing.name} is measured in {ing.unit} in {', '.join(users)}. Changing its "
                f"unit would change those quantities, so add a new ingredient instead.",
        );
    }
    ing.name = title;
    ing.unit = unit;
    ing.price = price;
    ing.allergens = clean_allergens(allergens);
    return Outcome(ok=True, message=f"Saved {title}.", id=id);
}

impl delete_ingredient(id: str) -> Outcome {
    ing = find_ingredient(id);
    if ing is None {
        return Outcome(ok=False, message="That ingredient is not in your larder.");
    }
    users = sorted([r.name for r in [ing <-:UsesIngredient:<-]]);
    if len(users) > 0 {
        return Outcome(
            ok=False,
            message=f"{ing.name} is used in {', '.join(users)}. Remove it from those recipes first.",
        );
    }
    name = ing.name;
    remove(ing);
    return Outcome(ok=True, message=f"Removed {name}.");
}
