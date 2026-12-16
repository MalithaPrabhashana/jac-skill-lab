impl ai_trouble(e: ByError) -> str {
    detail = str(e);
    if "401" in detail or "invalid_api_key" in detail {
        return "The AI service turned down the app's key.";
    }
    if "can't be reached" in detail or "timed out" in detail {
        return "The AI service could not be reached in time.";
    }
    if "429" in detail {
        return "The AI service is busy right now.";
    }
    if "doesn't fit" in detail {
        return "The AI's answer did not come back in a usable shape.";
    }
    return "The AI service did not answer.";
}

impl draft_from(read: ReadRecipe) -> Draft {
    items: list[DraftItem] = [];
    for it in read.items {
        if it.is_recipe {
            used = recipe_named(bare_name(it.name));
            if used is not None {
                items.append(
                    DraftItem(
                        name=used.name,
                        kind="recipe",
                        qty=it.quantity,
                        unit="servings",
                        match_id=jid(used),
                        note=it.note,
                    ),
                );
                continue;
            }
        }
        found = ingredient_named(bare_name(it.name));
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    kind="ingredient",
                    qty=it.quantity,
                    unit=found.unit,
                    match_id=jid(found),
                    price=found.price,
                    allergens=list(found.allergens),
                    note=it.note,
                ),
            );
        } else {
            unit = it.unit.strip().lower();
            plain = bare_name(it.name);
            items.append(
                DraftItem(
                    name=plain[:1].upper() + plain[1:],
                    kind="ingredient",
                    qty=it.quantity,
                    unit=unit if unit in UNITS else "g",
                    allergens=clean_allergens([a.strip().lower() for a in it.allergens]),
                    note=it.note,
                ),
            );
        }
    }
    return Draft(
        name=read.name.strip(),
        servings=max(1, read.servings),
        steps=clean_steps(read.steps),
        items=items,
    );
}

impl read_pasted(text: str) -> DraftReply {
    if len(text.strip()) < 20 {
        return DraftReply(ok=False, error="Paste a whole recipe: its ingredients and its steps.");
    }
    if len(text) > 20000 {
        return DraftReply(
            ok=False, error="That is too long for one recipe. Paste one recipe at a time."
        );
    }
    larder = [f"{i.name} ({i.unit})" for i in my_ingredients()];
    kept = [r.name for r in my_recipes()];
    try {
        read = read_recipe(text, larder, kept);
    } except ByError as e {
        print("read_pasted:", e);
        return DraftReply(ok=False, error=ai_trouble(e));
    }
    return DraftReply(ok=True, draft=draft_from(read));
}

impl save_draft(draft: Draft) -> Saved {
    problem = recipe_problem(draft.name, draft.servings);
    if problem != "" {
        return Saved(ok=False, message=problem);
    }
    if recipe_named(draft.name) is not None {
        return Saved(ok=False, message=f"You already have a recipe called {draft.name.strip()}.");
    }
    for it in draft.items {
        if it.qty <= 0.0 {
            return Saved(ok=False, message=f"Give {it.name} a quantity more than 0.");
        }
        if it.kind == "recipe" {
            if find_recipe(it.match_id) is None {
                return Saved(ok=False, message=f"{it.name} is not one of your recipes.");
            }
        } elif it.match_id != "" {
            if find_ingredient(it.match_id) is None {
                return Saved(ok=False, message=f"{it.name} is no longer in your larder.");
            }
        } else {
            trouble = ingredient_problem(it.name, it.unit, it.price, it.allergens);
            if trouble != "" {
                return Saved(ok=False, message=f"{it.name}: {trouble}");
            }
        }
    }
    made = root ++> Recipe(
        name=draft.name.strip(), servings=draft.servings, steps=clean_steps(draft.steps)
    );
    added: list[str] = [];
    for it in draft.items {
        if it.kind == "recipe" {
            used = find_recipe(it.match_id);
            if used is not None {
                links = [edge made ->:UsesRecipe:-> used];
                if len(links) > 0 {
                    links[0].servings += it.qty;
                } else {
                    made +>:UsesRecipe(servings=it.qty):+> used;
                }
            }
            continue;
        }
        ing = find_ingredient(it.match_id) if it.match_id != "" else ingredient_named(it.name);
        if ing is None {
            ing = root ++> Ingredient(
                name=it.name.strip(),
                unit=it.unit,
                price=it.price,
                allergens=clean_allergens(it.allergens),
            );
            added.append(ing.name);
        }
        uses = [edge made ->:UsesIngredient:-> ing];
        if len(uses) > 0 {
            uses[0].qty += it.qty;
        } else {
            made +>:UsesIngredient(qty=it.qty):+> ing;
        }
    }
    told = f"Saved {made.name}.";
    if len(added) > 0 {
        told += " Added to your larder: " + ", ".join(added) + ".";
    }
    return Saved(ok=True, message=told, id=jid(made));
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteReply {
    r = find_recipe(recipe_id);
    if r is None {
        return SubstituteReply(ok=False, error="That recipe is not yours.", allergen=allergen);
    }
    if allergen not in ALLERGENS {
        return SubstituteReply(
            ok=False, error="Pick one of the listed allergens.", allergen=allergen
        );
    }
    trails = [t for t in allergen_trails(r) if t.allergen == allergen];
    if len(trails) == 0 {
        return SubstituteReply(
            ok=False, error=f"{r.name} has no {allergen} in it.", allergen=allergen
        );
    }
    where: dict[str, str] = {};
    for src in trails[0].sources {
        place = " → ".join(src.via) if len(src.via) > 0 else r.name;
        if src.ingredient not in where {
            where[src.ingredient] = place;
        } elif place not in where[src.ingredient] {
            where[src.ingredient] = where[src.ingredient] + ", " + place;
        }
    }
    try {
        answer = suggest_swaps(r.name, allergen, list(where.keys()), list(r.steps));
    } except ByError as e {
        print("suggest_substitutes:", e);
        return SubstituteReply(ok=False, error=ai_trouble(e), allergen=allergen);
    }
    items = [
        Substitute(
            replaces=s.replaces,
            found_in=where.get(s.replaces, r.name),
            suggestion=s.suggestion,
            reason=s.reason,
        )
        for s in answer.swaps
    ];
    return SubstituteReply(ok=True, allergen=allergen, items=items);
}

impl bare_name(name: str) -> str {
    text = name.strip();
    if text.endswith(")") and " (" in text {
        return text[:text.rindex(" (")].strip();
    }
    return text;
}
