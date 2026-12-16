impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=list(i.allergens),
        used_in=len([i <-:UsesIngredient:<-]),
    );
}

impl check_ingredient(data: IngredientInput, id: str) -> str {
    name = data.name.strip();
    if name == "" {
        return "Give the ingredient a name.";
    }
    if len(name) > 80 {
        return "Keep the name under 80 characters.";
    }
    if data.unit not in UNITS {
        return f"The unit must be one of {', '.join(UNITS)}.";
    }
    if data.price < 0.0 {
        return "The price can't be negative.";
    }
    for a in data.allergens {
        if a not in ALLERGENS {
            return f"'{a}' is not one of the allergens Larder knows.";
        }
    }
    same = ingredient_named(name);
    if same is not None and jid(same) != id {
        return f"You already have an ingredient called {same.name}.";
    }
    return "";
}

impl make_ingredient(data: IngredientInput) -> Ingredient {
    return root ++> Ingredient(
        name=data.name.strip(),
        unit=data.unit,
        price=data.price,
        allergens=[a for a in ALLERGENS if a in data.allergens],
    );
}

impl list_ingredients -> list[IngredientView] {
    items = [ingredient_view(i) for i in [root --> [?:Ingredient]]];
    return sorted(items, key=lambda (v: IngredientView) -> str { v.name.lower() });
}

impl save_ingredient(id: str, data: IngredientInput) -> Outcome {
    problem = check_ingredient(data, id);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if id == "" {
        return Outcome(id=jid(make_ingredient(data)));
    }
    found = find_ingredient(id);
    if found is None {
        return Outcome(ok=False, error="That ingredient is no longer in your larder.");
    }
    found.name = data.name.strip();
    found.unit = data.unit;
    found.price = data.price;
    found.allergens = [a for a in ALLERGENS if a in data.allergens];
    return Outcome(id=id);
}

impl delete_ingredient(id: str) -> Outcome {
    found = find_ingredient(id);
    if found is None {
        return Outcome(ok=False, error="That ingredient is no longer in your larder.");
    }
    users = sorted([r.name for r in [found <-:UsesIngredient:<-]]);
    if users {
        return Outcome(
            ok=False,
            error=f"{found.name} is used in {', '.join(users)}. Take it out of those recipes first.",
        );
    }
    remove(found);
    return Outcome(id=id);
}
