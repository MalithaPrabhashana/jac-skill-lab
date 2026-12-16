impl ai_trouble(e: Exception) -> str {
    said = str(e);
    if "OPENAI_API_KEY" in said or "401" in said {
        return "The AI service refused the request: its API key is missing or wrong.";
    }
    if "can't be reached" in said or "timed out" in said {
        return "The AI service couldn't be reached. Check the connection and try again.";
    }
    if "429" in said {
        return "The AI service is busy right now. Wait a moment and try again.";
    }
    if "doesn't fit" in said {
        return "The AI's answer didn't make sense as a recipe. Try again, or tidy the text a "
            "little.";
    }
    return "The AI service didn't answer properly. Please try again.";
}

impl parse_recipe(text: str) -> DraftAnswer {
    if len(text.strip()) < 20 {
        return DraftAnswer(
            ok=False, error="Paste a whole recipe: its ingredients with amounts, and its steps."
        );
    }
    if len(text) > 20000 {
        return DraftAnswer(
            ok=False, error="That's too long for one recipe. Paste one recipe at a time."
        );
    }
    larder = [LarderEntry(name=i.name, unit=i.unit) for i in my_ingredients()];
    read: ReadRecipe | None = None;
    try {
        read = read_recipe(text, larder);
    } except ByError as e {
        print("parse_recipe:", e);
        return DraftAnswer(ok=False, error=ai_trouble(e));
    }
    if read is None or not read.is_recipe or len(read.items) == 0 {
        return DraftAnswer(
            ok=False,
            error="That doesn't look like a recipe. Paste one with its ingredients and steps.",
        );
    }
    items: list[DraftItem] = [];
    for it in read.items {
        found = ingredient_named(it.larder_name) if it.larder_name.strip() != "" else None;
        if found is None {
            found = ingredient_named(it.name);
        }
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    quantity=max(it.quantity, 0.0),
                    unit=found.unit,
                    ingredient_id=jid(found),
                    is_new=False,
                    price=found.price,
                    allergens=[a for a in ALLERGENS if a in found.allergens],
                ),
            );
        } else {
            unit = it.unit if it.unit in UNITS else "g";
            items.append(
                DraftItem(
                    name=it.name.strip(),
                    quantity=max(it.quantity, 0.0),
                    unit=unit,
                    is_new=True,
                    price=max(it.price_per_unit, 0.0),
                    allergens=[a for a in ALLERGENS if a in [x.lower() for x in it.allergens]],
                ),
            );
        }
    }
    draft = RecipeDraft(
        name=read.name.strip() or "Imported recipe",
        servings=max(read.servings, 1),
        steps=[s.strip() for s in read.steps if s.strip() != ""],
        items=items,
    );
    return DraftAnswer(ok=True, draft=draft);
}

impl save_draft(draft: RecipeDraft) -> Outcome {
    if draft.name.strip() == "" {
        return Outcome(ok=False, error="The recipe needs a name.");
    }
    if draft.servings < 1 {
        return Outcome(ok=False, error="The recipe makes at least 1 serving.");
    }
    if recipe_named(draft.name) is not None {
        return Outcome(
            ok=False,
            error=f"You already have a recipe called '{draft.name.strip()}'. Rename this one.",
        );
    }
    for it in draft.items {
        if it.name.strip() == "" {
            return Outcome(ok=False, error="Every ingredient needs a name.");
        }
        if it.quantity <= 0 {
            return Outcome(ok=False, error=f"Give {it.name} a quantity greater than 0.");
        }
        if it.unit not in UNITS {
            return Outcome(ok=False, error=f"{it.name}: the unit must be g, ml or piece.");
        }
        if it.price < 0 {
            return Outcome(ok=False, error=f"{it.name}: the price can't be negative.");
        }
    }
    made = Recipe(
        name=draft.name.strip(),
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    root ++> made;
    amounts: dict[str, float] = {};
    order: list[Ingredient] = [];
    for it in draft.items {
        ing = find_ingredient(it.ingredient_id) if it.ingredient_id != "" else None;
        if ing is None {
            ing = ingredient_named(it.name);
        }
        if ing is None {
            ing = Ingredient(
                name=it.name.strip(),
                unit=it.unit,
                price=it.price,
                allergens=[a for a in ALLERGENS if a in it.allergens],
            );
            root ++> ing;
        }
        key = jid(ing);
        if key not in amounts {
            order.append(ing);
            amounts[key] = 0.0;
        }
        amounts[key] = amounts[key] + it.quantity;
    }
    for ing in order {
        made +>:UsesIngredient(qty=amounts[jid(ing)]):+> ing;
    }
    return Outcome(ok=True, id=jid(made));
}

impl culprits_of(
    r: Recipe, allergen: str, scale: float, trail: list[str], seen: list[str]
) -> list[Culprit] {
    out: list[Culprit] = [];
    if jid(r) in seen {
        return out;
    }
    inside = seen + [jid(r)];
    for e in [edge r ->:UsesIngredient:->] {
        for i in [e -->] {
            if allergen in i.allergens {
                out.append(
                    Culprit(
                        name=i.name,
                        quantity=f"{round(e.qty * scale, 1)} {i.unit}",
                        path=" › ".join(trail + [i.name]),
                    ),
                );
            }
        }
    }
    for ue in [edge r ->:UsesRecipe:->] {
        for sub in [ue -->] {
            out = out
                + culprits_of(
                    sub,
                    allergen,
                    scale * ue.servings / max(sub.servings, 1),
                    trail + [sub.name],
                    inside,
                );
        }
    }
    return out;
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteAnswer {
    r = find_recipe(recipe_id);
    if r is None {
        return SubstituteAnswer(ok=False, error="That recipe is not one of yours.");
    }
    if allergen not in ALLERGENS {
        return SubstituteAnswer(ok=False, error="Pick one of the six allergens.");
    }
    found = culprits_of(r, allergen, 1.0, [], []);
    if len(found) == 0 {
        return SubstituteAnswer(ok=False, error=f"{r.name} has no {allergen} in it.");
    }
    names: list[str] = [];
    for c in found {
        if c.name not in names {
            names.append(c.name);
        }
    }
    try {
        answer = find_substitutes(r.name, allergen, found);
        return SubstituteAnswer(ok=True, culprits=names, suggestions=answer.suggestions);
    } except ByError as e {
        print("suggest_substitutes:", e);
        return SubstituteAnswer(ok=False, error=ai_trouble(e), culprits=names);
    }
}
