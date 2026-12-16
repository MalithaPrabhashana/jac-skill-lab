impl view_ingredient(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=i.allergens,
        uses=len([i <-:UsesIngredient:<-]),
    );
}

impl ingredient_named(name: str) -> Ingredient | None {
    wanted = name.lower();
    for i in my_ingredients() {
        if i.name.lower() == wanted {
            return i;
        }
    }
    return None;
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Ingredient {
    text = clean_name(name, "ingredient");
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit is g, ml or piece.");
    }
    if price < 0 {
        raise RemoteRejected(detail="A price can't be below zero.");
    }
    if ingredient_named(text) is not None {
        raise RemoteRejected(detail=f"Your larder already has {text}.");
    }
    return root ++> Ingredient(
        name=text, unit=unit, price=price, allergens=clean_allergens(allergens)
    );
}

impl list_ingredients -> list[IngredientView] {
    found = sorted(my_ingredients(), key=lambda (i: Ingredient) -> str { i.name.lower() });
    return [view_ingredient(i) for i in found];
}

impl create_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientView {
    return view_ingredient(add_ingredient(name, unit, price, allergens));
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView {
    i = find_ingredient(id);
    text = clean_name(name, "ingredient");
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit is g, ml or piece.");
    }
    if price < 0 {
        raise RemoteRejected(detail="A price can't be below zero.");
    }
    same = ingredient_named(text);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"Your larder already has {text}.");
    }
    i.name = text;
    i.unit = unit;
    i.price = price;
    i.allergens = clean_allergens(allergens);
    return view_ingredient(i);
}

impl delete_ingredient(id: str) -> bool {
    i = find_ingredient(id);
    users = [r.name for r in [i <-:UsesIngredient:<-]];
    if users {
        raise RemoteRejected(
            detail=f"{i.name} is used in {', '.join(users)}. Take it out of those recipes first."
        );
    }
    del i;
    return True;
}
