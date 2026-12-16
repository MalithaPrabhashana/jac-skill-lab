impl my_ingredients -> list[Ingredient] {
    return [root --> [?:Ingredient]];
}

impl my_recipes -> list[Recipe] {
    return [root --> [?:Recipe]];
}

impl find_ingredient(id: str) -> Ingredient {
    for i in my_ingredients() {
        if jid(i) == id {
            return i;
        }
    }
    raise RemoteRejected(detail="That ingredient is not in your larder.");
}

impl find_recipe(id: str) -> Recipe {
    for r in my_recipes() {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe is not in your cookbook.");
}

impl clean_name(name: str, what: str) -> str {
    text = " ".join(name.split());
    if text == "" {
        raise RemoteRejected(detail=f"Give the {what} a name.");
    }
    if len(text) > 80 {
        raise RemoteRejected(detail=f"Keep the {what}'s name under 80 characters.");
    }
    return text;
}

impl clean_allergens(given: list[str]) -> list[str] {
    for a in given {
        if a not in ALLERGENS {
            raise RemoteRejected(detail=f"'{a}' is not one of the allergens Larder knows.");
        }
    }
    return [a for a in ALLERGENS if a in given];
}
