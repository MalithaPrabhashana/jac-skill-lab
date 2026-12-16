impl to_draft(read: ReadRecipe) -> Draft {
    items: list[DraftItem] = [];
    for it in read.items {
        name = it.name.strip();
        if name == "" {
            continue;
        }
        q = it.quantity if it.quantity > 0 else 1.0;
        rec = recipe_named(name);
        ing = ingredient_named(name);
        if rec is not None and (it.is_recipe or ing is None) {
            items.append(
                DraftItem(
                    name=rec.name,
                    qty=q,
                    unit="servings",
                    kind="recipe",
                    match_id=jid(rec),
                    price=serving_cost(rec, {}),
                    allergens=allergens_of(rec),
                ),
            );
        } elif ing is not None {
            items.append(
                DraftItem(
                    name=ing.name,
                    qty=q,
                    unit=ing.unit,
                    kind="ingredient",
                    match_id=jid(ing),
                    price=ing.price,
                    allergens=ing.allergens,
                ),
            );
        } else {
            unit = it.unit.strip().lower();
            items.append(
                DraftItem(
                    name=name[0].upper() + name[1:],
                    qty=q,
                    unit=unit if unit in UNITS else "g",
                    kind="ingredient",
                    match_id="",
                    price=max(it.price_per_unit, 0.0),
                    allergens=clean_allergens(it.allergens),
                ),
            );
        }
    }
    steps = clean_steps(read.steps);
    servings = read.servings if read.servings > 0 else 4;
    return Draft(
        name=read.name.strip() or "Imported recipe",
        servings=min(servings, 1000),
        steps=steps,
        items=merge_items(items),
    );
}

impl merge_items(items: list[DraftItem]) -> list[DraftItem] {
    merged: list[DraftItem] = [];
    for it in items {
        key = it.kind + ":" + (it.match_id or it.name.lower());
        found = False;
        for m in merged {
            if m.kind + ":" + (m.match_id or m.name.lower()) == key {
                m.qty = m.qty + it.qty;
                found = True;
            }
        }
        if not found {
            merged.append(it);
        }
    }
    return merged;
}

impl explain(e: Exception) -> str {
    said = str(e).strip();
    print("larder: the AI call failed:", type(e).__name__, said);
    low = said.lower();
    if "answered 401" in low or "answered 403" in low or "api key" in low or "isn't set" in low {
        return "the AI service turned down Larder's key.";
    }
    if "answered 404" in low {
        return "the AI model Larder uses isn't available.";
    }
    if "answered 429" in low {
        return "the AI service is busy right now. Wait a moment and try again.";
    }
    if "answered 5" in low {
        return "the AI service had a problem. Try again in a moment.";
    }
    if "timed out" in low or "timeout" in low {
        return "the AI took too long to answer.";
    }
    if "doesn't fit" in low or "decode" in low {
        return "the AI's answer didn't make sense. Trying again usually helps.";
    }
    if "urlopen" in low or "connection" in low or "resolve" in low or "unreachable" in low {
        return "the AI service couldn't be reached.";
    }
    first = said.split("\n")[0];
    if len(first) > 160 {
        first = first[:160] + "…";
    }
    return first if first != "" else "something went wrong talking to the AI.";
}

impl read_pasted(text: str) -> ImportOutcome {
    if len(text.strip()) < 10 {
        return ImportOutcome(
            ok=False, error="Paste a recipe first: its ingredients and its method."
        );
    }
    if len(text) > 20000 {
        return ImportOutcome(
            ok=False, error="That's too long for one recipe. Paste just one recipe."
        );
    }
    larder = [f"{i.name} ({i.unit})" for i in my_ingredients()];
    recipes = [r.name for r in my_recipes()];
    try {
        read = read_recipe(text, larder, recipes);
    } except ByError as e {
        return ImportOutcome(ok=False, error="The AI couldn't read that recipe: " + explain(e));
    } except Exception as e {
        return ImportOutcome(ok=False, error="The AI couldn't answer: " + explain(e));
    }
    if len(read.items) == 0 {
        return ImportOutcome(
            ok=False,
            error="The AI found no ingredients in that text. Check it is a recipe and try again.",
        );
    }
    return ImportOutcome(ok=True, error="", draft=to_draft(read));
}

impl save_draft(draft: Draft) -> RecipeSummary {
    problem = check_recipe(draft.name, draft.servings);
    if problem != "" {
        raise RemoteRejected(detail=problem);
    }
    if recipe_named(draft.name) is not None {
        raise RemoteRejected(detail=f"You already have a recipe called '{draft.name.strip()}'.");
    }
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="The recipe needs at least one ingredient.");
    }
    items = merge_items(draft.items);
    for it in items {
        if not (it.qty > 0) {
            raise RemoteRejected(detail=f"Give {it.name or 'every item'} a quantity more than 0.");
        }
        if it.kind == "recipe" {
            if find_recipe(it.match_id) is None {
                raise RemoteRejected(
                    detail=f"The recipe '{it.name}' isn't in your larder any more."
                );
            }
        } elif it.match_id != "" {
            if find_ingredient(it.match_id) is None {
                raise RemoteRejected(detail=f"'{it.name}' isn't in your larder any more.");
            }
        } else {
            bad = check_ingredient(it.name, it.unit, it.price);
            if bad != "" {
                raise RemoteRejected(detail=f"{it.name or 'An ingredient'}: {bad}");
            }
        }
    }
    r = make_recipe(draft.name, draft.servings, draft.steps);
    for it in items {
        target = it.match_id;
        if it.kind == "ingredient" and target == "" {
            existing = ingredient_named(it.name);
            if existing is not None {
                target = jid(existing);
            } else {
                target = jid(make_ingredient(it.name, it.unit, it.price, it.allergens));
            }
        }
        connect_use(r, it.kind, target, it.qty);
    }
    return recipe_summary(r);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubOutcome {
    r = must_find(recipe_id);
    if allergen not in ALLERGENS {
        return SubOutcome(
            ok=False,
            error="Pick an allergen from the list.",
            allergen=allergen,
            ingredients=[],
            items=[],
        );
    }
    names = allergen_ingredients(r, allergen);
    if len(names) == 0 {
        return SubOutcome(
            ok=False,
            error=f"{r.name} has no {allergen}, so there is nothing to replace.",
            allergen=allergen,
            ingredients=[],
            items=[],
        );
    }
    try {
        ideas = suggest(r.name, allergen, names, r.steps);
    } except ByError as e {
        return SubOutcome(
            ok=False,
            error="The AI couldn't suggest substitutes: " + explain(e),
            allergen=allergen,
            ingredients=names,
            items=[],
        );
    } except Exception as e {
        return SubOutcome(
            ok=False,
            error="The AI couldn't answer: " + explain(e),
            allergen=allergen,
            ingredients=names,
            items=[],
        );
    }
    items = [
        Substitute(ingredient=i.ingredient, substitute=i.substitute, reason=i.reason)
        for i in ideas
        if i.substitute.strip() != ""
    ];
    if len(items) == 0 {
        return SubOutcome(
            ok=False,
            error="The AI gave no usable suggestions. Try again.",
            allergen=allergen,
            ingredients=names,
            items=[],
        );
    }
    return SubOutcome(ok=True, error="", allergen=allergen, ingredients=names, items=items);
}
