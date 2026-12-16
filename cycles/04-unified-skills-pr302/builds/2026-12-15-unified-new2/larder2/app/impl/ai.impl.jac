impl ai_failure(what: str, err: Exception) -> str {
    detail = str(err);
    if "OPENAI_API_KEY" in detail or "401" in detail or "api key" in detail.lower() {
        return f"The AI service refused the request while {what}: check the server's OpenAI key.";
    }
    if "can't be reached" in detail or "Connection refused" in detail {
        return f"The AI service can't be reached right now, so {what} didn't happen. Try again in "
            f"a moment.";
    }
    if "timed out" in detail.lower() or "timeout" in detail.lower() {
        return f"The AI took too long while {what}. Try again.";
    }
    return f"The AI couldn't finish {what}. Try again in a moment.";
}

impl pick_unit(unit: str) -> str {
    u = unit.strip().lower();
    if u in UNITS {
        return u;
    }
    if u in ["gram", "grams", "kg", "gr"] {
        return "g";
    }
    if u in ["millilitre", "milliliter", "ml.", "l", "litre", "liter"] {
        return "ml";
    }
    return "piece";
}

impl read_pasted_recipe(text: str) -> DraftResult {
    pasted = text.strip();
    if pasted == "" {
        return DraftResult(ok=False, error="Paste a recipe first.", draft=None);
    }
    if len(pasted) > 20000 {
        return DraftResult(
            ok=False, error="That's too long: paste one recipe at a time.", draft=None
        );
    }
    mine = [i for i in [root --> [?:Ingredient]]];
    larder = [LarderItem(name=i.name, unit=i.unit) for i in mine];
    got: ReadRecipe | None = None;
    try {
        got = read_recipe(pasted, larder);
    } except ByError as err {
        print("read_recipe failed:", err);
        return DraftResult(ok=False, error=ai_failure("reading the recipe", err), draft=None);
    }
    if got is None {
        return DraftResult(ok=False, error="The AI gave no recipe back. Try again.", draft=None);
    }
    items: list[DraftItem] = [];
    for g in got.ingredients {
        if clean_name(g.name) == "" {
            continue;
        }
        found = ingredient_named(g.larder_match) if g.larder_match.strip() != "" else None;
        if found is None {
            found = ingredient_named(g.name);
        }
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    quantity=max(g.quantity, 0.0),
                    unit=found.unit,
                    existing_id=jid(found),
                    price=found.price,
                    allergens=[a for a in ALLERGENS if a in found.allergens],
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=clean_name(g.name),
                    quantity=max(g.quantity, 0.0),
                    unit=pick_unit(g.unit),
                    existing_id="",
                    price=max(g.price_per_unit, 0.0),
                    allergens=[a for a in ALLERGENS if a in [x.lower() for x in g.allergens]],
                ),
            );
        }
    }
    merged: list[DraftItem] = [];
    for it in items {
        same = [
            m
            for m in merged
            if (it.existing_id != "" and m.existing_id == it.existing_id)
                or (
                    it.existing_id == ""
                    and m.existing_id == ""
                    and m.name.lower() == it.name.lower()
                )
        ];
        if len(same) > 0 {
            same[0].quantity = same[0].quantity + it.quantity;
        } else {
            merged.append(it);
        }
    }
    draft = RecipeDraft(
        name=clean_name(got.name) or "Untitled recipe",
        servings=max(got.servings, 1),
        steps=[s.strip() for s in got.steps if s.strip() != ""],
        items=merged,
    );
    return DraftResult(ok=True, error="", draft=draft);
}

impl save_draft(draft: RecipeDraft) -> Outcome {
    why = check_recipe(draft.name, draft.servings, "");
    if why != "" {
        return refused(why);
    }
    if len(draft.items) == 0 {
        return refused("The recipe has no ingredients to save.");
    }
    for it in draft.items {
        if clean_name(it.name) == "" {
            return refused("Every ingredient needs a name.");
        }
        if not (it.quantity > 0.0) {
            return refused(f"Give {it.name} a quantity above 0.");
        }
        if it.existing_id != "" {
            if find_ingredient(it.existing_id) is None {
                return refused(f"{it.name} is no longer in your larder.");
            }
        } else {
            if it.unit not in UNITS {
                return refused(f"{it.name}'s unit must be g, ml or piece.");
            }
            if it.price < 0.0 {
                return refused(f"{it.name}'s price can't be negative.");
            }
        }
    }
    made = root ++> Recipe(
        name=clean_name(draft.name), servings=draft.servings, steps=clean_steps(draft.steps)
    );
    totals: dict[str, float] = {};
    for it in draft.items {
        target: Ingredient | None = None;
        if it.existing_id != "" {
            target = find_ingredient(it.existing_id);
        } else {
            target = ingredient_named(it.name);
            if target is None {
                target = root ++> Ingredient(
                    name=clean_name(it.name),
                    unit=it.unit,
                    price=it.price,
                    allergens=[a for a in ALLERGENS if a in it.allergens],
                );
            }
        }
        if target is not None {
            key = jid(target);
            totals[key] = totals.get(key, 0.0) + it.quantity;
        }
    }
    for (key, q) in totals.items() {
        i = find_ingredient(key);
        if i is not None {
            made +>:UsesIngredient(quantity=q):+> i;
        }
    }
    return done(jid(made));
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult {
    r = find_recipe(recipe_id);
    if r is None {
        return SubstituteResult(ok=False, error="That recipe is not one of yours.", suggestions=[]);
    }
    if allergen not in ALLERGENS {
        return SubstituteResult(ok=False, error="Pick one of the allergens.", suggestions=[]);
    }
    views = [a for a in allergens_of(r) if a.allergen == allergen];
    if len(views) == 0 {
        return SubstituteResult(
            ok=False, error=f"{r.name} has no {allergen} in it.", suggestions=[]
        );
    }
    culprits: list[Culprit] = [];
    for s in views[0].sources {
        via = " → ".join(s.path);
        if not any([c.ingredient == s.ingredient and c.brought_by == via for c in culprits]) {
            culprits.append(Culprit(ingredient=s.ingredient, brought_by=via));
        }
    }
    got: Suggestions | None = None;
    try {
        got = suggest_swaps(r.name, r.steps, allergen, culprits);
    } except ByError as err {
        print("suggest_swaps failed:", err);
        return SubstituteResult(
            ok=False, error=ai_failure("suggesting substitutes", err), suggestions=[]
        );
    }
    if got is None or len(got.items) == 0 {
        return SubstituteResult(
            ok=False, error="The AI had no suggestions. Try again.", suggestions=[]
        );
    }
    out: list[Substitution] = [];
    for g in got.items {
        via = "";
        for c in culprits {
            if c.ingredient.lower() == g.ingredient.strip().lower() {
                via = c.brought_by;
            }
        }
        out.append(
            Substitution(
                ingredient=g.ingredient.strip(),
                brought_by=via,
                substitute=g.substitute.strip(),
                reason=g.reason.strip(),
            ),
        );
    }
    return SubstituteResult(ok=True, error="", suggestions=out);
}
