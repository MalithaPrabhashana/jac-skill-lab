impl unit_word(u: Unit) -> str {
    return u.name.lower();
}

impl allergen_words(found: list[Allergen]) -> list[str] {
    return ordered([a.name.lower() for a in found]);
}

impl parse_recipe(text: str) -> Draft {
    pasted = text.strip();
    if len(pasted) < 20 {
        refuse("Paste a whole recipe: its ingredients and its method.");
    }
    if len(pasted) > 20000 {
        refuse("That is too long for one recipe. Paste one recipe at a time.");
    }
    have = my_ingredients();
    mine = my_recipes();
    read: ReadRecipe | None = None;
    try {
        read = read_recipe(pasted, [f"{i.name} ({i.unit})" for i in have], [r.name for r in mine]);
    } except ByError as e {
        print("parse_recipe:", e);
        refuse("The AI couldn't read that recipe just now. Try again in a moment.");
    }
    if read is None {
        refuse("The AI gave no answer. Try again.");
    }
    got: ReadRecipe = read;
    lines: list[DraftLine] = [];
    for item in got.items {
        called = clean_name(item.name);
        if called == "" or item.qty <= 0 {
            continue;
        }
        if item.kind == ItemKind.RECIPE {
            match_r = [r for r in mine if r.name.lower() == called.lower()];
            if len(match_r) > 0 {
                lines.append(
                    DraftLine(
                        kind="recipe",
                        name=match_r[0].name,
                        qty=item.qty,
                        unit="servings",
                        existing_id=jid(match_r[0]),
                    ),
                );
                continue;
            }
        }
        match_i = [i for i in have if i.name.lower() == called.lower()];
        if len(match_i) > 0 {
            i = match_i[0];
            lines.append(
                DraftLine(
                    kind="ingredient",
                    name=i.name,
                    qty=item.qty,
                    unit=i.unit,
                    existing_id=jid(i),
                    price=i.price,
                    allergens=i.allergens,
                ),
            );
            continue;
        }
        lines.append(
            DraftLine(
                kind="ingredient",
                name=called[0].upper() + called[1:],
                qty=item.qty,
                unit=unit_word(item.unit),
                existing_id="",
                price=max(item.price_per_unit, 0.0),
                allergens=allergen_words(item.allergens),
            ),
        );
    }
    merged: list[DraftLine] = [];
    for l in lines {
        same = [m for m in merged if m.kind == l.kind and m.name.lower() == l.name.lower()];
        if len(same) > 0 and same[0].unit == l.unit {
            same[0].qty += l.qty;
        } else {
            merged.append(l);
        }
    }
    return Draft(
        name=clean_name(got.name) or "Imported recipe",
        servings=max(got.servings, 1),
        steps=[s.strip() for s in got.steps if s.strip() != ""],
        lines=merged,
    );
}

impl save_draft(draft: Draft) -> RecipeDetail {
    if len(draft.lines) == 0 {
        refuse("The recipe uses nothing yet. Add at least one ingredient.");
    }
    made = create_recipe(draft.name, draft.servings, draft.steps);
    r = find_recipe(made.id);
    ingredient_qty: dict[str, float] = {};
    recipe_qty: dict[str, float] = {};
    for l in draft.lines {
        if l.qty <= 0 {
            refuse(f"Give {l.name} a quantity more than zero.");
        }
        if l.kind == "recipe" {
            s = find_recipe(l.existing_id);
            recipe_qty[jid(s)] = recipe_qty.get(jid(s), 0.0) + l.qty;
            continue;
        }
        i: Ingredient | None = None;
        if l.existing_id != "" {
            i = find_ingredient(l.existing_id);
        } else {
            called = clean_name(l.name);
            for other in [root --> [?:Ingredient]] {
                if other.name.lower() == called.lower() {
                    i = other;
                }
            }
            if i is None {
                picked = check_ingredient(called, l.unit, l.price, l.allergens);
                i = root ++> Ingredient(name=called, unit=l.unit, price=l.price, allergens=picked);
            }
        }
        if i is not None {
            ingredient_qty[jid(i)] = ingredient_qty.get(jid(i), 0.0) + l.qty;
        }
    }
    for (key, qty) in ingredient_qty.items() {
        set_use(made.id, "ingredient", key, qty);
    }
    for (key, qty) in recipe_qty.items() {
        set_use(made.id, "recipe", key, qty);
    }
    return detail(r);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> list[Suggestion] {
    r = find_recipe(recipe_id);
    if allergen not in ALLERGENS {
        refuse("Pick one of the six allergens.");
    }
    found = carriers(r, allergen);
    if len(found) == 0 {
        refuse(f"{r.name} has no {allergen} in it.");
    }
    names = [p[-1] for p in found];
    swaps: list[Swap] = [];
    try {
        where_used = [
            p[-1]
                + (
                    ": directly in " + r.name
                        if len(p) == 1
                        else ": in "
                            + ", inside ".join(list(reversed(p[:-1])))
                            + ", inside "
                            + r.name
                )
            for p in found
        ];
        swaps = find_swaps(r.name, allergen, names, where_used, [i.name for i in my_ingredients()]);
    } except ByError as e {
        print("suggest_substitutes:", e);
        refuse("The AI couldn't suggest substitutes just now. Try again in a moment.");
    }
    out: list[Suggestion] = [];
    for s in swaps {
        route: list[str] = [s.ingredient];
        for p in found {
            if p[-1].lower() == s.ingredient.strip().lower() {
                route = p;
            }
        }
        out.append(
            Suggestion(ingredient=route[-1], substitute=s.substitute, reason=s.reason, path=route)
        );
    }
    if len(out) == 0 {
        refuse("The AI had no substitutes to suggest. Try again.");
    }
    return out;
}
