impl check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> str {
    if name.strip() == "" {
        return "An ingredient needs a name.";
    }
    if unit not in UNITS {
        return f"The unit must be one of {', '.join(UNITS)}.";
    }
    if price < 0 {
        return "The price can't be negative.";
    }
    for a in allergens {
        if a not in ALLERGENS {
            return f"'{a}' is not a known allergen.";
        }
    }
    return "";
}

impl view_ingredient(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=[a for a in ALLERGENS if a in i.allergens],
        used_in=len([i <-:UsesIngredient:<-]),
    );
}

impl list_ingredients -> list[IngredientView] {
    found = sorted(my_ingredients(), key=lambda (i: Ingredient) -> str { i.name.lower() });
    return [view_ingredient(i) for i in found];
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    problem = check_ingredient(name, unit, price, allergens);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if ingredient_named(name) is not None {
        return Outcome(ok=False, error=f"You already have an ingredient called '{name.strip()}'.");
    }
    made = Ingredient(name=name.strip(), unit=unit, price=price, allergens=allergens);
    root ++> made;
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
    same = ingredient_named(name);
    if same is not None and jid(same) != id {
        return Outcome(ok=False, error=f"You already have an ingredient called '{name.strip()}'.");
    }
    found.name = name.strip();
    found.unit = unit;
    found.price = price;
    found.allergens = allergens;
    return Outcome(ok=True, id=id);
}

impl delete_ingredient(id: str) -> Outcome {
    found = find_ingredient(id);
    if found is None {
        return Outcome(ok=False, error="That ingredient is not in your larder.");
    }
    users = [r.name for r in [found <-:UsesIngredient:<-]];
    if len(users) > 0 {
        return Outcome(
            ok=False,
            error=f"{found.name} is used in {', '.join(users)}. Take it out of those recipes first.",
        );
    }
    remove(found);
    return Outcome(ok=True, id=id);
}
