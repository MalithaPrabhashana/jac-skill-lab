impl clean_allergens(given: list[str]) -> list[str] {
    wanted = {a.strip().lower() for a in given};
    return [a for a in ALLERGENS if a in wanted];
}

impl check_ingredient(name: str, unit: str, price: float) -> str {
    if name.strip() == "" {
        return "An ingredient needs a name.";
    }
    if unit not in UNITS {
        return "The unit must be g, ml or piece.";
    }
    if price < 0 {
        return "The price can't be negative.";
    }
    return "";
}

impl my_ingredients -> list[Ingredient] {
    return [root --> [?:Ingredient]];
}

impl find_ingredient(id: str) -> Ingredient | None {
    for i in my_ingredients() {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl ingredient_named(called: str) -> Ingredient | None {
    key = called.strip().lower();
    for i in my_ingredients() {
        if i.name.lower() == key {
            return i;
        }
    }
    return None;
}

impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=i.allergens,
        used_by=len([i <-:UsesIngredient:<-]),
    );
}

impl make_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Ingredient {
    problem = check_ingredient(name, unit, price);
    if problem != "" {
        raise RemoteRejected(detail=problem);
    }
    if ingredient_named(name) is not None {
        raise RemoteRejected(detail=f"'{name.strip()}' is already in your larder.");
    }
    return root ++> Ingredient(
        name=name.strip(), unit=unit, price=price, allergens=clean_allergens(allergens)
    );
}

impl list_ingredients -> list[IngredientView] {
    found = sorted(my_ingredients(), key=lambda (i: Ingredient) -> str { i.name.lower() });
    return [ingredient_view(i) for i in found];
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientView {
    return ingredient_view(make_ingredient(name, unit, price, allergens));
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView {
    i = find_ingredient(id);
    if i is None {
        raise RemoteRejected(detail="That ingredient isn't in your larder.");
    }
    problem = check_ingredient(name, unit, price);
    if problem != "" {
        raise RemoteRejected(detail=problem);
    }
    same = ingredient_named(name);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"'{name.strip()}' is already in your larder.");
    }
    i.name = name.strip();
    i.unit = unit;
    i.price = price;
    i.allergens = clean_allergens(allergens);
    return ingredient_view(i);
}

impl delete_ingredient(id: str) -> bool {
    i = find_ingredient(id);
    if i is None {
        return False;
    }
    del i;
    return True;
}
