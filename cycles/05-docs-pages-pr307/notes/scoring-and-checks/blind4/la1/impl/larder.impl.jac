impl check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> str {
    if name.strip() == "" {
        return "Give the ingredient a name.";
    }
    if unit not in UNITS {
        return "The unit must be g, ml or piece.";
    }
    if price < 0.0 {
        return "The price can't be below zero.";
    }
    for a in allergens {
        if a not in ALLERGENS {
            return f"'{a}' is not one of the allergens Larder knows.";
        }
    }
    return "";
}

impl list_ingredients -> list[IngredientView] {
    found = [ingredient_view(i) for i in [root --> [?:Ingredient]]];
    return sorted(found, key=lambda (v: IngredientView) -> str { v.name.lower() });
}

impl save_ingredient(id: str, name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    problem = check_ingredient(name, unit, price, allergens);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    same = ingredient_named(name);
    if same is not None and jid(same) != id {
        return Outcome(ok=False, error=f"There is already an ingredient called {same.name}.");
    }
    kept = [a for a in ALLERGENS if a in allergens];
    if id == "" {
        made = root ++> Ingredient(name=name.strip(), unit=unit, price=price, allergens=kept);
        return Outcome(ok=True, id=jid(made));
    }
    i = find_ingredient(id);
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
    i = find_ingredient(id);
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
