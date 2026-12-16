impl ai_failure(e: Exception) -> str {
    said = str(e).strip();
    if "OPENAI_API_KEY" in said or "401" in said or "api key" in said.lower() {
        return "The AI service refused the request. Check the server's OpenAI key, then try again.";
    }
    if "timed out" in said.lower() or "timeout" in said.lower() {
        return "The AI took too long to answer. Try again.";
    }
    if len(said) > 160 {
        said = said[:160] + "…";
    }
    return "The AI couldn't answer just now"
        + (f" ({said})" if said != "" else "")
        + ". Try again.";
}

impl known_allergens(given: list[str]) -> list[str] {
    low = [a.strip().lower() for a in given];
    return [a for a in ALLERGENS if a in low];
}

impl draft_of(read: ReadRecipe) -> RecipeDraft {
    items: list[DraftItem] = [];
    for it in read.items {
        found = ingredient_named(it.larder_match) if it.larder_match.strip() != "" else None;
        if found is None {
            found = ingredient_named(it.name);
        }
        unit = it.unit.strip().lower();
        if unit not in UNITS {
            unit = "piece";
        }
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    quantity=round(it.quantity, 2),
                    unit=found.unit,
                    match_id=jid(found),
                    price=found.price,
                    allergens=found.allergens,
                    note=it.note.strip(),
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=clean_name(it.name),
                    quantity=round(it.quantity, 2),
                    unit=unit,
                    price=max(it.price_per_unit, 0.0),
                    allergens=known_allergens(it.allergens),
                    note=it.note.strip(),
                ),
            );
        }
    }
    return RecipeDraft(
        name=clean_name(read.name),
        servings=max(read.servings, 1),
        steps=[s.strip() for s in read.steps if s.strip() != ""],
        items=items,
    );
}

impl read_pasted_text(text: str) -> DraftResult {
    pasted = text.strip();
    if len(pasted) < 20 {
        raise RemoteRejected(detail="Paste a whole recipe: its ingredients and its method.");
    }
    if len(pasted) > 20000 {
        raise RemoteRejected(
            detail="That's too long for one recipe. Paste only the recipe itself."
        );
    }
    larder = [LarderEntry(name=i.name, unit=i.unit) for i in ingredients()];
    try {
        read = read_recipe(pasted, larder);
    } except ByError as e {
        return DraftResult(error=ai_failure(e));
    } except Exception as e {
        return DraftResult(error=ai_failure(e));
    }
    if not read.is_recipe or len(read.items) == 0 {
        return DraftResult(
            error="The AI couldn't find a recipe in that text. Check that it lists ingredients, "
                "then try again.",
        );
    }
    return DraftResult(draft=draft_of(read));
}

impl save_draft_now(draft: RecipeDraft) -> Recipe {
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="The recipe needs at least one ingredient.");
    }
    r = make_recipe(RecipeForm(name=draft.name, servings=draft.servings, steps=draft.steps));
    for it in draft.items {
        if it.quantity <= 0 {
            raise RemoteRejected(detail=f"Give {it.name} a quantity above zero.");
        }
        ing: Ingredient | None = None;
        if it.match_id != "" {
            ing = find_ingredient(it.match_id);
        } else {
            ing = ingredient_named(it.name);
            if ing is None {
                ing = add_ingredient(it.name, it.unit, it.price, it.allergens);
            }
        }
        if ing is not None {
            add_use(r, "ingredient", jid(ing), it.quantity);
        }
    }
    return r;
}

impl substitutes_for(r: Recipe, allergen: str) -> SubstituteResult {
    if allergen not in ALLERGENS {
        raise RemoteRejected(detail=f"'{allergen}' is not an allergen Larder knows.");
    }
    found = [a for a in allergens_of(r) if a.allergen == allergen];
    if len(found) == 0 {
        raise RemoteRejected(detail=f"{r.name} contains no {allergen}.");
    }
    culprits: list[str] = [];
    for s in found[0].sources {
        if s.ingredient not in culprits {
            culprits.append(s.ingredient);
        }
    }
    totals: dict[str, float] = {};
    ingredient_totals(r, 1.0, totals);
    everything = sorted([i.name for i in ingredients() if jid(i) in totals]);
    try {
        ideas = suggest_swaps(r.name, allergen, culprits, everything);
    } except ByError as e {
        return SubstituteResult(allergen=allergen, brought_by=culprits, error=ai_failure(e));
    } except Exception as e {
        return SubstituteResult(allergen=allergen, brought_by=culprits, error=ai_failure(e));
    }
    picks = [
        Substitute(ingredient=i.ingredient, substitute=i.substitute, reason=i.reason)
        for i in ideas
        if i.substitute.strip() != ""
    ];
    if len(picks) == 0 {
        return SubstituteResult(
            allergen=allergen,
            brought_by=culprits,
            error="The AI had no substitutes to suggest. Try again.",
        );
    }
    return SubstituteResult(allergen=allergen, brought_by=culprits, suggestions=picks);
}
