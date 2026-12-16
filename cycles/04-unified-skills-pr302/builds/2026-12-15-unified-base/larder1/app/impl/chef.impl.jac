impl ai_problem(err: Exception) -> str {
    said = str(err);
    if "OPENAI_API_KEY" in said or "401" in said or "key" in said.lower() {
        return "The AI service refused the request: its API key is missing or wrong.";
    }
    if "timed out" in said.lower() or "timeout" in said.lower() {
        return "The AI service took too long to answer. Try again.";
    }
    return "The AI service couldn't answer just now. Try again in a moment.";
}

impl ai_read_recipe(text: str) -> RecipeDraft {
    pasted = text.strip();
    if len(pasted) < 20 {
        raise RemoteRejected(detail="Paste a whole recipe: its ingredients and its steps.");
    }
    if len(pasted) > 20000 {
        raise RemoteRejected(detail="That text is too long. Paste one recipe at a time.");
    }
    stock = [root --> [?:Ingredient]];
    larder = [LarderEntry(name=ing.name, unit=ing.unit) for ing in stock];
    read: ReadRecipe | None = None;
    try {
        read = read_recipe(pasted, larder);
    } except ByError as err {
        print("ai_read_recipe:", err);
        return RecipeDraft(name="", servings=1, steps=[], items=[], error=ai_problem(err));
    } except Exception as err {
        print("ai_read_recipe:", err);
        return RecipeDraft(name="", servings=1, steps=[], items=[], error=ai_problem(err));
    }
    if read is None or not read.is_recipe or len(read.items) == 0 {
        return RecipeDraft(
            name="",
            servings=1,
            steps=[],
            items=[],
            error="The AI couldn't find a recipe in that text. Check it has ingredients and steps.",
        );
    }
    by_name: dict[str, Ingredient] = {};
    for ing in stock {
        by_name[ing.name.lower()] = ing;
    }
    items: list[DraftItem] = [];
    for it in read.items {
        title = clean_name(it.name);
        if title == "" {
            continue;
        }
        found = by_name.get(it.larder_match.strip().lower(), None);
        if found is None {
            found = by_name.get(title.lower(), None);
        }
        unit = it.unit.strip().lower();
        if unit not in UNITS {
            unit = "g";
        }
        qty = it.quantity if it.quantity > 0.0 else 1.0;
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    qty=qty,
                    unit=found.unit,
                    match_id=jid(found),
                    price=found.price,
                    allergens=found.allergens,
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=title,
                    qty=qty,
                    unit=unit,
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
    return RecipeDraft(
        name=clean_name(read.name) or "Imported recipe",
        servings=max(1, min(read.servings, 1000)),
        steps=clean_steps(read.steps),
        items=items,
        error="",
    );
}

impl ai_substitutes(recipe_id: str, allergen: str) -> SubstituteResult {
    if allergen not in ALLERGENS {
        raise RemoteRejected(detail=f"'{allergen}' is not an allergen Larder knows.");
    }
    r = find_recipe(recipe_id);
    found: dict[str, list[list[str]]] = {};
    collect_paths(r, [], found, 0);
    chains = found.get(allergen, []);
    if len(chains) == 0 {
        return SubstituteResult(
            allergen=allergen,
            suggestions=[],
            error=f"{r.name} has no {allergen} in it, so there is nothing to substitute.",
        );
    }
    via_of: dict[str, str] = {};
    for chain in chains {
        culprit = chain[-1];
        via = " → ".join(chain[:-1]);
        if culprit not in via_of {
            via_of[culprit] = via;
        }
    }
    culprits = [name for name in via_of];
    sources = [
        (name + ": used by " + via_of[name])
            if via_of[name] != ""
            else (name + ": used by the dish itself")
        for name in via_of
    ];
    totals: dict[str, float] = {};
    expand(r, 1.0, totals, []);
    others = [
        ing.name
        for ing in [root --> [?:Ingredient]]
        if jid(ing) in totals and ing.name not in via_of
    ];
    subs = [s.name for s in [r ->:UsesRecipe:->]];
    described = r.name + (" (uses " + ", ".join(subs) + ")" if len(subs) > 0 else "");
    swaps: list[Swap] = [];
    try {
        swaps = suggest_swaps(described, allergen, culprits, sources, others);
    } except ByError as err {
        print("ai_substitutes:", err);
        return SubstituteResult(allergen=allergen, suggestions=[], error=ai_problem(err));
    } except Exception as err {
        print("ai_substitutes:", err);
        return SubstituteResult(allergen=allergen, suggestions=[], error=ai_problem(err));
    }
    suggestions: list[Suggestion] = [];
    for s in swaps {
        if s.substitute.strip() == "" {
            continue;
        }
        named = s.ingredient.strip();
        for name in culprits {
            if named.lower().startswith(name.lower()) {
                named = name;
            }
        }
        suggestions.append(
            Suggestion(
                ingredient=named,
                via=via_of.get(named, ""),
                substitute=s.substitute.strip(),
                reason=s.reason.strip(),
            ),
        );
    }
    if len(suggestions) == 0 {
        return SubstituteResult(
            allergen=allergen,
            suggestions=[],
            error="The AI didn't suggest any substitutes. Try again.",
        );
    }
    return SubstituteResult(allergen=allergen, suggestions=suggestions, error="");
}
