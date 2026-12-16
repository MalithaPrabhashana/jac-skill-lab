impl read_draft(text: str) -> RecipeDraft {
    if text.strip() == "" {
        raise RemoteRejected(detail="Paste a recipe first.");
    }
    larder = [i for i in [root --> [?:Ingredient]]];
    recipes = [r for r in [root --> [?:Recipe]]];
    try {
        got = read_recipe(
            text, [LarderItem(name=i.name, unit=i.unit) for i in larder], [r.name for r in recipes]
        );
    } except ByError as err {
        raise RemoteRejected(
            detail=f"The AI couldn't read that recipe: {ai_trouble(err)}. Try again."
        );
    }
    items: list[DraftItem] = [];
    for it in got.items {
        hit = [
            i
            for i in larder
            if i.name.lower() == it.larder_match.strip().lower()
                or i.name.lower() == it.name.strip().lower()
        ];
        sub = [r for r in recipes if r.name.lower() == it.recipe_match.strip().lower()];
        qty = it.quantity if it.quantity > 0 else 1.0;
        if len(sub) > 0 and it.recipe_match.strip() != "" {
            items.append(
                DraftItem(
                    name=sub[0].name,
                    quantity=qty,
                    unit="servings",
                    kind="recipe",
                    match_id=jid(sub[0]),
                    price=0.0,
                    allergens=[],
                ),
            );
        } elif len(hit) > 0 {
            items.append(
                DraftItem(
                    name=hit[0].name,
                    quantity=qty,
                    unit=hit[0].unit,
                    kind="existing",
                    match_id=jid(hit[0]),
                    price=hit[0].price,
                    allergens=list(hit[0].allergens),
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=it.name.strip(),
                    quantity=qty,
                    unit=it.unit if it.unit in UNITS else "g",
                    kind="new",
                    match_id="",
                    price=max(it.price_guess, 0.0),
                    allergens=[a for a in ALLERGENS if a in it.allergens],
                ),
            );
        }
    }
    return RecipeDraft(
        name=got.name.strip() or "Pasted recipe",
        servings=max(got.servings, 1),
        steps=[s.strip() for s in got.steps if s.strip() != ""],
        items=items,
    );
}

impl swaps_for(r: Recipe, allergen: str) -> list[Substitute] {
    if allergen not in ALLERGENS {
        raise RemoteRejected(detail=f"'{allergen}' is not an allergen Larder knows.");
    }
    found = [info for info in allergen_info(r) if info.allergen == allergen];
    if len(found) == 0 {
        raise RemoteRejected(detail=f"{r.name} has no {allergen} in it.");
    }
    culprits = [
        s.ingredient + (" (in " + " › ".join(s.path) + ")" if len(s.path) > 0 else "")
        for s in found[0].sources
    ];
    others = [u.name for u in recipe_detail(r).uses];
    try {
        return suggest_swaps(r.name, allergen, culprits, others);
    } except ByError as err {
        raise RemoteRejected(
            detail=f"The AI couldn't suggest substitutes: {ai_trouble(err)}. Try again."
        );
    }
}

impl ai_trouble(err: ByError) -> str {
    said = str(err).lower();
    if "reached" in said or "connection" in said {
        return "the AI service can't be reached right now";
    }
    if "timed out" in said or "timeout" in said {
        return "the AI took too long to answer";
    }
    if "fit" in said or "decode" in said {
        return "its answer didn't come back in a usable form";
    }
    if "401" in said or "key" in said {
        return "the AI service turned the request away";
    }
    if "429" in said or "rate" in said {
        return "the AI service is busy";
    }
    return "the AI service returned an error";
}
