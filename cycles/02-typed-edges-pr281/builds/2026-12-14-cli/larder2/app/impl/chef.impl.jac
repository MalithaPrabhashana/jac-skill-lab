impl friendly(e: ByError) -> str {
    said = str(e);
    if "OPENAI_API_KEY" in said or "401" in said or "Incorrect API key" in said {
        return "The AI service refused the request: the server's API key is missing or wrong.";
    }
    if "timed out" in said or "timeout" in said.lower() {
        return "The AI took too long to answer. Try again.";
    }
    if "429" in said {
        return "The AI service is busy right now. Wait a moment and try again.";
    }
    return "The AI couldn't answer: " + said;
}

impl draft_recipe(text: str) -> Draft {
    pasted = text.strip();
    if len(pasted) < 20 {
        return Draft(ok=False, error="Paste a whole recipe: its ingredients and its method.");
    }
    if len(pasted) > 20000 {
        return Draft(ok=False, error="That text is too long. Paste one recipe at a time.");
    }
    stock = [root --> [?:Ingredient]];
    try {
        got = read_recipe(pasted, [Stocked(name=i.name, unit=i.unit) for i in stock], ALLERGENS);
    } except ByError as e {
        return Draft(ok=False, error=friendly(e));
    }
    if not got.is_recipe or len(got.items) == 0 {
        return Draft(
            ok=False,
            error="That doesn't look like a recipe. Paste one with its ingredients and steps.",
        );
    }
    by_name: dict[str, Ingredient] = {};
    for i in stock {
        by_name[i.name.lower()] = i;
    }
    items: list[DraftItem] = [];
    for it in got.items {
        match_name = it.larder_name.strip().lower();
        if match_name == "" and it.name.strip().lower() in by_name {
            match_name = it.name.strip().lower();
        }
        found = by_name.get(match_name, None);
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    qty=max(it.quantity, 0.0),
                    unit=found.unit,
                    existing=jid(found),
                    price=found.price,
                    allergens=found.allergens,
                    note=it.note,
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=it.name.strip(),
                    qty=max(it.quantity, 0.0),
                    unit=it.unit if it.unit in UNITS else "g",
                    existing="",
                    price=max(it.price_per_unit, 0.0),
                    allergens=clean_allergens(it.allergens),
                    note=it.note,
                ),
            );
        }
    }
    return Draft(
        ok=True,
        name=got.name.strip(),
        servings=max(got.servings, 1),
        steps=[s.strip() for s in got.steps if s.strip() != ""],
        items=items,
    );
}

impl save_draft(draft: Draft) -> Outcome {
    called = draft.name.strip();
    if called == "" {
        return Outcome(ok=False, message="Give the recipe a name.");
    }
    if draft.servings < 1 {
        return Outcome(ok=False, message="A recipe makes at least 1 serving.");
    }
    if len([r for r in [root --> [?:Recipe]] if r.name.lower() == called.lower()]) > 0 {
        return Outcome(
            ok=False, message=f"You already have a recipe called {called}. Choose another name."
        );
    }
    for it in draft.items {
        if it.existing == "" and it.name.strip() == "" {
            return Outcome(ok=False, message="Every new ingredient needs a name.");
        }
        if it.qty <= 0 {
            return Outcome(
                ok=False, message=f"Give {it.name or 'each ingredient'} a quantity above 0."
            );
        }
        if it.existing != "" and own_ingredient(it.existing) is None {
            return Outcome(
                ok=False, message=f"{it.name} isn't in your larder any more. Read the recipe again."
            );
        }
        if it.existing == "" and (it.unit not in UNITS or it.price < 0) {
            return Outcome(ok=False, message=f"Check the unit and price of {it.name}.");
        }
    }
    made = root ++> Recipe(
        name=called,
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    added = 0;
    for it in draft.items {
        ing = own_ingredient(it.existing) if it.existing != "" else None;
        if ing is None {
            same = [
                i
                for i in [root --> [?:Ingredient]]
                if i.name.lower() == it.name.strip().lower()
            ];
            if len(same) > 0 {
                ing = same[0];
            } else {
                ing = root ++> Ingredient(
                    name=it.name.strip(),
                    unit=it.unit,
                    price=it.price,
                    allergens=clean_allergens(it.allergens),
                );
                added += 1;
            }
        }
        joined = False;
        for e in [edge made ->:UsesIngredient:->] {
            if [e -->][0] == ing {
                e.qty = e.qty + it.qty;
                joined = True;
            }
        }
        if not joined {
            made +>:UsesIngredient(qty=it.qty):+> ing;
        }
    }
    more = f" and added {added} new ingredient" + ("" if added == 1 else "s") + " to your larder"
        if added > 0
        else "";
    return Outcome(ok=True, message=f"Saved {called}{more}.", id=jid(made));
}

impl substitutes(recipe_id: str, allergen: str) -> Advice {
    r = own_recipe(recipe_id);
    if r is None {
        return Advice(ok=False, error="That recipe isn't yours.", allergen=allergen);
    }
    if allergen not in ALLERGENS {
        return Advice(ok=False, error="Pick one of the six allergens.", allergen=allergen);
    }
    deep = allergen_map(r, {});
    culprits = deep.get(allergen, []);
    if len(culprits) == 0 {
        return Advice(ok=True, allergen=allergen, culprits=[], swaps=[]);
    }
    everything: list[str] = [];
    for names in deep.values() {
        everything = everything + [n for n in names if n not in everything];
    }
    everything = everything + [n for n in every_ingredient(r) if n not in everything];
    try {
        got = find_substitutes(r.name, allergen, culprits, everything);
    } except ByError as e {
        return Advice(ok=False, error=friendly(e), allergen=allergen, culprits=culprits);
    }
    swaps = [
        Swap(
            ingredient=i.ingredient.strip(),
            substitute=i.substitute.strip(),
            reason=i.reason.strip(),
        )
        for i in got.ideas
        if i.substitute.strip() != ""
    ];
    if len(swaps) == 0 {
        return Advice(
            ok=False,
            error="The AI gave no usable suggestions. Try again.",
            allergen=allergen,
            culprits=culprits,
        );
    }
    return Advice(ok=True, allergen=allergen, culprits=culprits, swaps=swaps);
}
