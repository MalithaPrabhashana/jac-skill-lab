impl ai_problem(e: Exception) -> str {
    text = str(e).strip();
    print("AI call failed:", text);
    low = text.lower();
    if "can't be reached" in low or "timed out" in low or "timeout" in low {
        return "The AI service couldn't be reached. Check the connection and try again.";
    }
    if "429" in low or "rate" in low or "overloaded" in low {
        return "The AI service is busy right now. Wait a moment and try again.";
    }
    if "401" in low or "403" in low or "key" in low {
        return "The AI service refused Larder's request (its API key may be missing or invalid).";
    }
    if "doesn't fit" in low or "decode" in low {
        return "The AI's answer didn't come back in a form Larder could use. Try again.";
    }
    return "The AI couldn't answer this time. Try again.";
}

impl read_pasted(text: str) -> Draft {
    pasted = text.strip();
    if len(pasted) < 20 {
        raise RemoteRejected(detail="Paste a whole recipe: its ingredients and its steps.");
    }
    if len(pasted) > 20000 {
        raise RemoteRejected(detail="That's longer than a recipe. Paste one recipe at a time.");
    }
    pantry = my_ingredients();
    larder = [PantryEntry(name=i.name, unit=i.unit) for i in pantry];
    by_name = {i.name.lower(): i for i in pantry};
    try {
        got = read_recipe(pasted, larder);
    } except ByError as e {
        return Draft(name="", servings=1, steps=[], items=[], error=ai_problem(e));
    }
    items: list[DraftItem] = [];
    for it in got.items {
        found = by_name.get(it.larder_match.strip().lower())
            or by_name.get(it.name.strip().lower());
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    qty=max(it.quantity, 0.0),
                    unit=found.unit,
                    match_id=jid(found),
                    price=found.price,
                    allergens=found.allergens,
                ),
            );
        } else {
            unit = it.unit.strip().lower();
            items.append(
                DraftItem(
                    name=it.name.strip(),
                    qty=max(it.quantity, 0.0),
                    unit=unit if unit in UNITS else "g",
                    match_id="",
                    price=max(it.price_per_unit, 0.0),
                    allergens=[
                        a
                        for a in ALLERGENS
                        if a in [x.strip().lower() for x in it.allergens]
                    ],
                ),
            );
        }
    }
    return Draft(
        name=got.name.strip(),
        servings=max(got.servings, 1),
        steps=[s.strip() for s in got.steps if s.strip()],
        items=items,
        error="",
    );
}

impl save_draft(draft: Draft) -> RecipeSummary {
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="The recipe has no ingredients to save.");
    }
    r = add_recipe(draft.name, draft.servings, draft.steps);
    for it in draft.items {
        if it.qty <= 0 {
            raise RemoteRejected(
                detail=f"Give {it.name or 'each ingredient'} a quantity above zero."
            );
        }
        if it.match_id != "" {
            i = find_ingredient(it.match_id);
        } else {
            same = ingredient_named(" ".join(it.name.split()));
            i = same
                if same is not None
                else add_ingredient(it.name, it.unit, it.price, it.allergens);
        }
        use_ingredient(r, i, it.qty);
    }
    return summary(r);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> Suggestions {
    r = find_recipe(recipe_id);
    if allergen not in ALLERGENS {
        raise RemoteRejected(detail="Choose one of the six allergens.");
    }
    sources: list[SourceLine] = [];
    for c in chains(r, allergen) {
        sources.append(SourceLine(ingredient=c[-1], path=" → ".join([r.name] + c), quantity=""));
    }
    if len(sources) == 0 {
        return Suggestions(allergen=allergen, items=[], error=f"{r.name} has no {allergen} in it.");
    }
    for link in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [link -->][0];
        for s in sources {
            if s.ingredient == i.name and s.path == r.name + " → " + i.name {
                s.quantity = f"{round(link.qty, 2)} {i.unit}";
            }
        }
    }
    try {
        got = suggest_swaps(r.name, allergen, sources, r.steps);
    } except ByError as e {
        return Suggestions(allergen=allergen, items=[], error=ai_problem(e));
    }
    paths = {s.ingredient.lower(): s.path for s in sources};
    items = [
        Suggestion(
            replaces=s.replaces,
            path=paths.get(s.replaces.lower(), ""),
            use_instead=s.use_instead,
            reason=s.reason,
        )
        for s in got.swaps
    ];
    if len(items) == 0 {
        return Suggestions(
            allergen=allergen, items=[], error="The AI gave no suggestions. Try again."
        );
    }
    return Suggestions(allergen=allergen, items=items, error="");
}
