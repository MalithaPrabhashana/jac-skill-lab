impl done(id: str = "") -> Outcome {
    return Outcome(ok=True, error="", id=id);
}

impl refused(why: str) -> Outcome {
    return Outcome(ok=False, error=why, id="");
}

impl clean_name(text: str) -> str {
    return " ".join(text.split());
}

impl find_ingredient(id: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    return None;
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

impl check_ingredient(
    name: str, unit: str, price: float, allergens: list[str], own_id: str
) -> str {
    if clean_name(name) == "" {
        return "Give the ingredient a name.";
    }
    if unit not in UNITS {
        return f"The unit must be one of {', '.join(UNITS)}.";
    }
    if price < 0.0 {
        return "The price can't be negative.";
    }
    for a in allergens {
        if a not in ALLERGENS {
            return f"'{a}' is not an allergen Larder knows.";
        }
    }
    same = ingredient_named(name);
    if same is not None and jid(same) != own_id {
        return f"You already have an ingredient called '{same.name}'.";
    }
    return "";
}

impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=[a for a in ALLERGENS if a in i.allergens],
        used_by=sorted([r.name for r in [i <-:UsesIngredient:<-]]),
    );
}

impl list_ingredients -> list[IngredientView] {
    found = [ingredient_view(i) for i in [root --> [?:Ingredient]]];
    return sorted(found, key=lambda (v: IngredientView) -> str { v.name.lower() });
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    why = check_ingredient(name, unit, price, allergens, "");
    if why != "" {
        return refused(why);
    }
    made = root ++> Ingredient(
        name=clean_name(name),
        unit=unit,
        price=price,
        allergens=[a for a in ALLERGENS if a in allergens],
    );
    return done(jid(made));
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome {
    i = find_ingredient(id);
    if i is None {
        return refused("That ingredient is not in your larder.");
    }
    why = check_ingredient(name, unit, price, allergens, id);
    if why != "" {
        return refused(why);
    }
    i.name = clean_name(name);
    i.unit = unit;
    i.price = price;
    i.allergens = [a for a in ALLERGENS if a in allergens];
    return done(id);
}

impl delete_ingredient(id: str) -> Outcome {
    i = find_ingredient(id);
    if i is None {
        return refused("That ingredient is not in your larder.");
    }
    users = sorted([r.name for r in [i <-:UsesIngredient:<-]]);
    if len(users) > 0 {
        return refused(
            f"{i.name} is used by {', '.join(users)}. Take it out of those recipes first."
        );
    }
    remove(i);
    return done(id);
}
