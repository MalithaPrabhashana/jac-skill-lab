impl ai_trouble(e: ByError) -> str {
    said = str(e);
    if "OPENAI_API_KEY" in said or "401" in said {
        return "The AI service isn't set up correctly on the server (no valid API key).";
    }
    if "can't be reached" in said or "timed out" in said {
        return "The AI service didn't answer in time. Check the connection and try again.";
    }
    if "model_not_found" in said or "answered 404" in said {
        return "The AI model set for this server isn't available. Ask whoever runs Larder to pick "
            "another.";
    }
    if "429" in said {
        return "The AI service is busy right now. Wait a moment and try again.";
    }
    if "doesn't fit" in said {
        return "The AI gave an answer that couldn't be read. Try again.";
    }
    return "The AI request failed. Try again.";
}

impl to_draft(parsed: ParsedRecipe) -> RecipeDraft {
    items: list[DraftItem] = [];
    for p in parsed.items {
        found = ingredient_named(p.larder_name) if p.larder_name.strip() != "" else None;
        if found is None {
            found = ingredient_named(p.name);
        }
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    qty=max(p.quantity, 0.0),
                    unit=found.unit,
                    match_id=jid(found),
                    price=found.price,
                    allergens=list(found.allergens),
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=p.name.strip(),
                    qty=max(p.quantity, 0.0),
                    unit=p.unit if p.unit in UNITS else "g",
                    price=max(p.price_per_unit, 0.0),
                    allergens=clean_allergens(p.allergens),
                ),
            );
        }
    }
    return RecipeDraft(
        name=parsed.name.strip(),
        servings=max(parsed.servings, 1),
        steps=clean_steps(parsed.steps),
        items=items,
    );
}

impl import_recipe(text: str) -> ImportResult {
    if text.strip() == "" {
        return ImportResult(ok=False, error="Paste a recipe first.");
    }
    if len(text) > 20000 {
        return ImportResult(ok=False, error="That text is too long. Paste one recipe at a time.");
    }
    larder = [LarderEntry(name=i.name, unit=i.unit) for i in my_ingredients()];
    try {
        parsed = read_recipe(text, larder);
    } except ByError as e {
        print("import_recipe:", e);
        return ImportResult(ok=False, error=ai_trouble(e));
    }
    if len(parsed.items) == 0 {
        return ImportResult(
            ok=False,
            error="The AI found no ingredients in that text. Check it is a recipe and try again.",
        );
    }
    return ImportResult(ok=True, draft=to_draft(parsed));
}

impl save_draft(draft: RecipeDraft) -> Saved {
    problem = check_recipe(draft.name, draft.servings);
    if problem != "" {
        return Saved(ok=False, error=problem);
    }
    if recipe_named(draft.name) is not None {
        return Saved(
            ok=False,
            error=f"You already have a recipe called {draft.name.strip()}. Rename this one.",
        );
    }
    if len(draft.items) == 0 {
        return Saved(ok=False, error="The recipe uses nothing. Keep at least one ingredient.");
    }
    for d in draft.items {
        if d.qty <= 0.0 {
            return Saved(ok=False, error=f"Give {d.name or 'each ingredient'} a quantity above 0.");
        }
        if d.match_id != "" {
            if find_ingredient(d.match_id) is None {
                return Saved(ok=False, error=f"{d.name} is no longer in your larder.");
            }
        } else {
            trouble = check_ingredient(d.name, d.unit, d.price);
            if trouble != "" {
                return Saved(ok=False, error=f"{d.name or 'An ingredient'}: {trouble}");
            }
        }
    }
    r = root ++> Recipe(
        name=draft.name.strip(), servings=draft.servings, steps=clean_steps(draft.steps)
    );
    for d in draft.items {
        ing = find_ingredient(d.match_id) if d.match_id != "" else ingredient_named(d.name);
        if ing is None {
            ing = root ++> Ingredient(
                name=d.name.strip(),
                unit=d.unit,
                price=d.price,
                allergens=clean_allergens(d.allergens),
            );
        }
        kept = [edge r ->:Uses:-> ing];
        if kept {
            kept[0].qty = kept[0].qty + d.qty;
        } else {
            r +>:Uses(qty=d.qty):+> ing;
        }
    }
    return Saved(ok=True, id=jid(r));
}

impl find_substitutes(recipe_id: str, allergen: str) -> SubstituteResult {
    r = find_recipe(recipe_id);
    if r is None {
        return SubstituteResult(ok=False, error="That recipe is not yours.");
    }
    if allergen not in ALLERGENS {
        return SubstituteResult(ok=False, error="Pick one of the listed allergens.");
    }
    through: dict[str, list[str]] = {};
    for t in r.trails() {
        if t.allergen == allergen {
            name = t.path[-1];
            via = " → ".join(t.path[:-1]) if len(t.path) > 1 else "used directly";
            through[name] = through.get(name, []) + [via];
        }
    }
    if len(through) == 0 {
        return SubstituteResult(ok=False, error=f"{r.name} has no {allergen} in it.");
    }
    culprits = [Culprit(ingredient=k, through="; ".join(v)) for (k, v) in through.items()];
    try {
        plan = suggest_swaps(r.name, allergen, culprits);
    } except ByError as e {
        print("find_substitutes:", e);
        return SubstituteResult(ok=False, error=ai_trouble(e));
    }
    return SubstituteResult(
        ok=True,
        suggestions=[
            Suggestion(ingredient=s.ingredient, substitute=s.substitute, reason=s.reason)
            for s in plan.swaps
        ],
    );
}
