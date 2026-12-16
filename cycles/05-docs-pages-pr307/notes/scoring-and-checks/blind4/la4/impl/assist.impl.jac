impl larder_lines -> list[str] {
    return [f"{i.name} ({i.unit})" for i in [root --> [?:Ingredient]]];
}

impl draft_from(read: ReadRecipe) -> Draft {
    items: list[DraftItem] = [];
    for it in read.items {
        if it.quantity <= 0 or clean_name(it.name) == "" {
            continue;
        }
        unit = it.unit.lower() if it.unit.lower() in UNITS else "piece";
        kept = [a for a in ALLERGENS if a in [x.lower() for x in it.allergens]];
        item = DraftItem(
            kind="ingredient",
            name=clean_name(it.name),
            quantity=round(it.quantity, 3),
            unit=unit,
            price=round(max(it.price_per_unit, 0.0), 5),
            allergens=kept,
            note=it.original,
        );
        sub = recipe_named(it.name) if it.is_recipe else None;
        ing = ingredient_named(it.name);
        if sub is not None {
            item.kind = "recipe";
            item.name = sub.name;
            item.existing_id = jid(sub);
            item.unit = "servings";
            item.allergens = allergens_of(sub);
        } elif ing is not None {
            item.name = ing.name;
            item.existing_id = jid(ing);
            item.unit = ing.unit;
            item.price = ing.price;
            item.allergens = [a for a in ALLERGENS if a in ing.allergens];
        }
        items.append(item);
    }
    return Draft(
        name=clean_name(read.name),
        servings=max(read.servings, 1),
        steps=[s.strip() for s in read.steps if s.strip() != ""],
        items=items,
    );
}

impl ai_failure(what: str, e: Exception) -> str {
    said = str(e);
    print(f"larder: AI call failed ({what}): {said}");
    low = said.lower();
    why = "The AI service couldn't be reached. Check your connection and try again.";
    if "401" in said or "403" in said or "api key" in low or "isn't set" in low {
        why = "The AI service didn't accept the app's API key.";
    } elif "429" in said or "quota" in low or "rate" in low {
        why = "The AI service is busy or over its limit. Wait a moment and try again.";
    } elif "timed out" in low or "timeout" in low {
        why = "The AI took too long to answer. Try again.";
    } elif "fit" in low or "decode" in low or "json" in low {
        why = "The AI's answer didn't come back in a form Larder could use. Try again.";
    } elif " 5" in said or "500" in said or "502" in said or "503" in said {
        why = "The AI service had a problem on its side. Try again shortly.";
    }
    return f"The AI couldn't {what}. {why}";
}

impl import_recipe(text: str) -> Draft {
    if text.strip() == "" {
        return Draft(error="Paste a recipe first.");
    }
    if len(text) > 20000 {
        return Draft(error="That's too long for one recipe: paste at most 20,000 characters.");
    }
    try {
        read = read_recipe(text, larder_lines(), [r.name for r in [root --> [?:Recipe]]]);
    } except ByError as e {
        return Draft(error=ai_failure("read that recipe", e));
    } except Exception as e {
        return Draft(error=ai_failure("read that recipe", e));
    }
    draft = draft_from(read);
    if len(draft.items) == 0 {
        draft.error = "The AI found no ingredients in that text. Check it is a recipe and try "
            "again.";
    }
    return draft;
}

impl save_draft(draft: Draft) -> RecipeDetail {
    check_recipe(draft.name, draft.servings);
    if recipe_named(draft.name) is not None {
        raise RemoteRejected(
            detail=f"You already have a recipe called '{clean_name(draft.name)}'. Rename this one."
        );
    }
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="The recipe uses nothing yet.");
    }
    for it in draft.items {
        if it.quantity <= 0 {
            raise RemoteRejected(detail=f"Give {it.name or 'every item'} a quantity more than 0.");
        }
        if it.kind == "recipe" {
            find_recipe(it.existing_id);
        } elif it.existing_id != "" {
            find_ingredient(it.existing_id);
        } else {
            check_ingredient(it.name, it.unit, it.price, it.allergens);
        }
    }
    r = root ++> Recipe(
        name=clean_name(draft.name),
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    amounts: dict[str, float] = {};
    for it in draft.items {
        if it.kind == "recipe" {
            sub = find_recipe(it.existing_id);
            amounts["r" + jid(sub)] = amounts.get("r" + jid(sub), 0.0) + it.quantity;
            use_recipe(r, sub, amounts["r" + jid(sub)]);
            continue;
        }
        ing = find_ingredient(it.existing_id)
            if it.existing_id != ""
            else ingredient_named(it.name);
        if ing is None {
            ing = root ++> Ingredient(
                name=clean_name(it.name),
                unit=it.unit,
                price=it.price,
                allergens=[a for a in ALLERGENS if a in it.allergens],
            );
        }
        amounts["i" + jid(ing)] = amounts.get("i" + jid(ing), 0.0) + it.quantity;
        use_ingredient(r, ing, amounts["i" + jid(ing)]);
    }
    return detail(r);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteAnswer {
    r = find_recipe(recipe_id);
    if allergen not in ALLERGENS {
        raise RemoteRejected(detail=f"'{allergen}' is not an allergen Larder knows.");
    }
    culprits: list[Culprit] = [];
    seen: set[str] = set();
    for t in traces(r) {
        if t.allergen != allergen {
            continue;
        }
        through = " → ".join([r.name] + [p.name for p in t.path]);
        key = t.ingredient + "|" + through;
        if key not in seen {
            seen.add(key);
            culprits.append(Culprit(ingredient=t.ingredient, reached_through=through));
        }
    }
    if len(culprits) == 0 {
        raise RemoteRejected(detail=f"{r.name} doesn't contain {allergen}.");
    }
    try {
        plan = suggest_swaps(r.name, allergen, culprits);
    } except ByError as e {
        return SubstituteAnswer(allergen=allergen, error=ai_failure("suggest substitutes", e));
    } except Exception as e {
        return SubstituteAnswer(allergen=allergen, error=ai_failure("suggest substitutes", e));
    }
    found = [
        Substitute(
            ingredient=s.ingredient,
            substitute=s.substitute,
            reason=s.reason,
            where=s.reached_through,
        )
        for s in plan.suggestions
        if s.substitute.strip() != ""
    ];
    if len(found) == 0 {
        return SubstituteAnswer(allergen=allergen, error="The AI gave no substitutes. Try again.");
    }
    return SubstituteAnswer(allergen=allergen, suggestions=found);
}
