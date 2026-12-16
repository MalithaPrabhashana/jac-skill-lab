impl clean_allergens(given: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in [g.strip().lower() for g in given]];
}

impl check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> str {
    if name.strip() == "" {
        return "Give the ingredient a name.";
    }
    if len(name.strip()) > 80 {
        return "Keep the name under 80 characters.";
    }
    if unit not in UNITS {
        return "The unit must be g, ml or piece.";
    }
    if price < 0 {
        return "The price can't be negative.";
    }
    for a in allergens {
        if a.strip().lower() not in ALLERGENS {
            return f"'{a}' is not one of the allergens Larder knows: " + ", ".join(ALLERGENS) + ".";
        }
    }
    return "";
}

impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=list(i.allergens),
        used_by=sorted([r.name for r in [i <-:UsesIngredient:<-]]),
    );
}

impl list_ingredients -> list[IngredientView] {
    return [ingredient_view(i) for i in my_ingredients()];
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    problem = check_ingredient(name, unit, price, allergens);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if find_ingredient_named(name) is not None {
        return Outcome(ok=False, error=f"You already have an ingredient called '{name.strip()}'.");
    }
    made = root ++> Ingredient(
        name=name.strip(), unit=unit, price=price, allergens=clean_allergens(allergens)
    );
    return Outcome(ok=True, id=jid(made));
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome {
    found = find_ingredient(id);
    if found is None {
        return Outcome(ok=False, error="That ingredient is not in your larder.");
    }
    problem = check_ingredient(name, unit, price, allergens);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    same = find_ingredient_named(name);
    if same is not None and jid(same) != id {
        return Outcome(ok=False, error=f"You already have an ingredient called '{name.strip()}'.");
    }
    found.name = name.strip();
    found.unit = unit;
    found.price = price;
    found.allergens = clean_allergens(allergens);
    return Outcome(ok=True, id=id);
}

impl delete_ingredient(id: str) -> Outcome {
    found = find_ingredient(id);
    if found is None {
        return Outcome(ok=False, error="That ingredient is not in your larder.");
    }
    users = sorted([r.name for r in [found <-:UsesIngredient:<-]]);
    if len(users) > 0 {
        return Outcome(
            ok=False,
            error=f"'{found.name}' is used by "
                + ", ".join(users)
                + ". Remove it from those recipes first.",
        );
    }
    remove(found);
    return Outcome(ok=True, id=id);
}
