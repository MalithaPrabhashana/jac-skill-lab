impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=[a for a in ALLERGENS if a in i.allergens],
        used_in=len(recipes_using(i)),
    );
}

impl checked_fields(name: str, unit: str, price: float, allergens: list[str], keep: str) -> str {
    clean = clean_name(name, "ingredient");
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit must be g, ml or piece.");
    }
    if price < 0 {
        raise RemoteRejected(detail="The price can't be negative.");
    }
    for a in allergens {
        if a not in ALLERGENS {
            raise RemoteRejected(detail=f"'{a}' is not one of the allergens Larder knows.");
        }
    }
    for other in [root --> [?:Ingredient]] {
        if jid(other) != keep and other.name.lower() == clean.lower() {
            raise RemoteRejected(
                detail=f"Your larder already has an ingredient called {other.name}."
            );
        }
    }
    return clean;
}

impl list_ingredients -> list[IngredientView] {
    found = sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
    return [ingredient_view(i) for i in found];
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientView {
    clean = checked_fields(name, unit, price, allergens, "");
    made = root ++> Ingredient(
        name=clean, unit=unit, price=price, allergens=[a for a in ALLERGENS if a in allergens]
    );
    return ingredient_view(made);
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView {
    found = my_ingredient(id);
    clean = checked_fields(name, unit, price, allergens, id);
    found.name = clean;
    found.unit = unit;
    found.price = price;
    found.allergens = [a for a in ALLERGENS if a in allergens];
    return ingredient_view(found);
}

impl delete_ingredient(id: str) {
    found = my_ingredient(id);
    del found;
}
