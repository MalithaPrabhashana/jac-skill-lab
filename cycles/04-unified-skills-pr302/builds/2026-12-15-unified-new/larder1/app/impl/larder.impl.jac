impl info_of(i: Ingredient) -> IngredientInfo {
    return IngredientInfo(
        id=jid(i), name=i.name, unit=i.unit, price=i.price, allergens=list(i.allergens)
    );
}

impl own_ingredient(id: str) -> Ingredient {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    raise RemoteRejected(detail="That ingredient is not in your larder.");
}

impl find_ingredient(called: str) -> Ingredient | None {
    key = called.strip().lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.lower() == key {
            return i;
        }
    }
    return None;
}

impl checked_name(name: str, what: str) -> str {
    clean = " ".join(name.split());
    if clean == "" {
        raise RemoteRejected(detail=f"Give the {what} a name.");
    }
    if len(clean) > 80 {
        raise RemoteRejected(detail=f"Keep the {what}'s name under 80 characters.");
    }
    return clean;
}

impl checked_fields(unit: str, price: float, allergens: list[str]) -> list[str] {
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit must be g, ml or piece.");
    }
    if price < 0 {
        raise RemoteRejected(detail="The price can't be negative.");
    }
    picked: list[str] = [];
    for a in ALLERGENS {
        if a in allergens {
            picked.append(a);
        }
    }
    for a in allergens {
        if a not in ALLERGENS {
            raise RemoteRejected(detail=f"'{a}' is not one of the allergens Larder knows.");
        }
    }
    return picked;
}

impl list_ingredients -> list[IngredientInfo] {
    found = [info_of(i) for i in [root --> [?:Ingredient]]];
    return sorted(found, key=lambda (x: IngredientInfo) -> str { x.name.lower() });
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientInfo {
    clean = checked_name(name, "ingredient");
    picked = checked_fields(unit, price, allergens);
    if find_ingredient(clean) is not None {
        raise RemoteRejected(detail=f"Your larder already has {clean}.");
    }
    made = root ++> Ingredient(name=clean, unit=unit, price=price, allergens=picked);
    return info_of(made);
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo {
    i = own_ingredient(id);
    clean = checked_name(name, "ingredient");
    picked = checked_fields(unit, price, allergens);
    other = find_ingredient(clean);
    if other is not None and jid(other) != id {
        raise RemoteRejected(detail=f"Your larder already has {clean}.");
    }
    i.name = clean;
    i.unit = unit;
    i.price = price;
    i.allergens = picked;
    return info_of(i);
}
