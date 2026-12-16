impl clean_name(name: str) -> str {
    text = " ".join(name.split());
    if text == "" {
        raise RemoteRejected(detail="Give it a name.");
    }
    if len(text) > 80 {
        raise RemoteRejected(detail="Keep the name under 80 characters.");
    }
    return text;
}

impl check_ingredient(unit: str, price: float, allergens: list[str]) -> list[str] {
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit must be g, ml or piece.");
    }
    if price < 0.0 or price > 1000000.0 {
        raise RemoteRejected(detail="The price per unit must be zero or more.");
    }
    for a in allergens {
        if a not in ALLERGENS {
            raise RemoteRejected(detail=f"'{a}' is not an allergen Larder knows.");
        }
    }
    return [a for a in ALLERGENS if a in allergens];
}

impl my_ingredients -> list[Ingredient] {
    return [root --> [?:Ingredient]];
}

impl find_ingredient(id: str) -> Ingredient {
    for i in my_ingredients() {
        if jid(i) == id {
            return i;
        }
    }
    raise RemoteRejected(detail="That ingredient is not in your larder.");
}

impl ingredient_named(name: str) -> Ingredient | None {
    key = name.lower();
    for i in my_ingredients() {
        if i.name.lower() == key {
            return i;
        }
    }
    return None;
}

impl ingredient_users(i: Ingredient) -> list[str] {
    return sorted([r.name for r in [i <-:UsesIngredient:<-]]);
}

impl ingredient_info(i: Ingredient) -> IngredientInfo {
    return IngredientInfo(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=i.allergens,
        used_in=ingredient_users(i),
    );
}

impl list_ingredients -> list[IngredientInfo] {
    items = sorted(my_ingredients(), key=lambda (i: Ingredient) -> str { i.name.lower() });
    return [ingredient_info(i) for i in items];
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientInfo {
    text = clean_name(name);
    kept = check_ingredient(unit, price, allergens);
    if ingredient_named(text) is not None {
        raise RemoteRejected(detail=f"You already have an ingredient called '{text}'.");
    }
    made = root ++> Ingredient(name=text, unit=unit, price=price, allergens=kept);
    return ingredient_info(made);
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo {
    item = find_ingredient(id);
    text = clean_name(name);
    kept = check_ingredient(unit, price, allergens);
    other = ingredient_named(text);
    if other is not None and jid(other) != id {
        raise RemoteRejected(detail=f"You already have an ingredient called '{text}'.");
    }
    item.name = text;
    item.unit = unit;
    item.price = price;
    item.allergens = kept;
    return ingredient_info(item);
}

impl delete_ingredient(id: str) -> bool {
    item = find_ingredient(id);
    users = ingredient_users(item);
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"'{item.name}' is used in "
                + ", ".join(users)
                + ". Remove it from those recipes first.",
        );
    }
    remove(item);
    return True;
}
