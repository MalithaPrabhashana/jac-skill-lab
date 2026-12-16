impl clean_name(text: str) -> str {
    return " ".join(text.split());
}

impl check_unit(unit: str) -> str {
    if unit not in UNITS {
        raise RemoteRejected(detail=f"The unit must be one of {', '.join(UNITS)}.");
    }
    return unit;
}

impl check_allergens(given: list[str]) -> list[str] {
    for a in given {
        if a not in ALLERGENS {
            raise RemoteRejected(detail=f"'{a}' is not an allergen Larder knows.");
        }
    }
    return [a for a in ALLERGENS if a in given];
}

impl ingredients -> list[Ingredient] {
    return sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
}

impl find_ingredient(id: str) -> Ingredient {
    found = jobj(id);
    if isinstance(found, Ingredient) and found in [root --> [?:Ingredient]] {
        return found;
    }
    raise RemoteRejected(detail="That ingredient is not in your larder.");
}

impl ingredient_named(called: str) -> Ingredient | None {
    want = clean_name(called).lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.lower() == want {
            return i;
        }
    }
    return None;
}

impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i), name=i.name, unit=i.unit, price=i.price, allergens=i.allergens
    );
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Ingredient {
    called = clean_name(name);
    if called == "" {
        raise RemoteRejected(detail="Give the ingredient a name.");
    }
    if price < 0 {
        raise RemoteRejected(detail="The price can't be below zero.");
    }
    if ingredient_named(called) is not None {
        raise RemoteRejected(detail=f"Your larder already has {called}.");
    }
    return root ++> Ingredient(
        name=called, unit=check_unit(unit), price=price, allergens=check_allergens(allergens)
    );
}

impl edit_ingredient(form: IngredientForm) -> Ingredient {
    if form.id == "" {
        return add_ingredient(form.name, form.unit, form.price, form.allergens);
    }
    i = find_ingredient(form.id);
    called = clean_name(form.name);
    if called == "" {
        raise RemoteRejected(detail="Give the ingredient a name.");
    }
    if form.price < 0 {
        raise RemoteRejected(detail="The price can't be below zero.");
    }
    same = ingredient_named(called);
    if same is not None and same is not i {
        raise RemoteRejected(detail=f"Your larder already has {called}.");
    }
    i.name = called;
    i.unit = check_unit(form.unit);
    i.price = form.price;
    i.allergens = check_allergens(form.allergens);
    return i;
}
