impl known_items -> list[KnownItem] {
    items = [
        KnownItem(name=i.name, unit=i.unit, kind="ingredient")
        for i in [root --> [?:Ingredient]]
    ];
    items += [
        KnownItem(name=r.name, unit="serving", kind="recipe", makes=r.servings)
        for r in [root --> [?:Recipe]]
    ];
    return items;
}

impl to_line(item: ReadItem) -> DraftLine {
    qty = round(max(item.quantity, 0.0), 2);
    ing = ingredient_named(item.name);
    if ing is not None {
        return DraftLine(
            name=ing.name,
            qty=qty,
            unit=ing.unit,
            kind="ingredient",
            match_id=jid(ing),
            price=ing.price,
            allergens=list(ing.allergens),
        );
    }
    rec = recipe_named(item.name);
    if rec is not None {
        return DraftLine(name=rec.name, qty=qty, unit="serving", kind="recipe", match_id=jid(rec));
    }
    unit = item.unit if item.unit in UNITS else "g";
    return DraftLine(
        name=item.name.strip(),
        qty=qty,
        unit=unit,
        kind="ingredient",
        match_id="",
        price=round(max(item.price_per_unit, 0.0), 5),
        allergens=[a for a in ALLERGENS if a in [x.lower() for x in item.allergens]],
    );
}

impl merge_lines(lines: list[DraftLine]) -> list[DraftLine] {
    out: list[DraftLine] = [];
    for line in lines {
        same = [o for o in out if o.name.lower() == line.name.lower() and o.kind == line.kind];
        if same and same[0].unit == line.unit {
            same[0].qty = round(same[0].qty + line.qty, 2);
        } elif line.name != "" {
            out.append(line);
        }
    }
    return out;
}

impl friendly(e: Exception) -> str {
    text = str(e);
    if "isn't set" in text or "401" in text {
        return "The AI service isn't set up on the server (no valid API key).";
    }
    if "timed out" in text.lower() or "timeout" in text.lower() {
        return "The AI took too long to answer. Try again.";
    }
    if "doesn't fit" in text {
        return "The AI's answer didn't make sense as a recipe. Try again, or tidy the text a "
            "little.";
    }
    return "The AI couldn't answer right now. Try again in a moment.";
}

impl draft_from_text(text: str) -> DraftResult {
    pasted = text.strip();
    if len(pasted) < 20 {
        return DraftResult(ok=False, error="Paste a whole recipe: its ingredients and its method.");
    }
    if len(pasted) > 15000 {
        return DraftResult(
            ok=False, error="That's too long for one recipe. Paste fewer than 15,000 characters."
        );
    }
    try {
        found = read_recipe(pasted, known_items());
    } except ByError as e {
        print("draft_from_text: the model failed:", e);
        return DraftResult(ok=False, error=friendly(e));
    }
    lines = merge_lines([to_line(item) for item in found.items]);
    if not lines {
        return DraftResult(
            ok=False, error="The AI found no ingredients in that text. Is it a recipe?"
        );
    }
    draft = RecipeDraft(
        name=found.name.strip() or "Imported recipe",
        servings=min(max(found.servings, 1), 1000),
        steps=[s.strip() for s in found.steps if s.strip() != ""],
        lines=lines,
    );
    return DraftResult(draft=draft);
}

impl save_draft(draft: RecipeDraft) -> Outcome {
    name = draft.name.strip();
    if name == "" {
        return Outcome(ok=False, error="Give the recipe a name.");
    }
    if recipe_named(name) is not None {
        return Outcome(
            ok=False, error=f"You already have a recipe called {name}. Rename this one."
        );
    }
    if draft.servings < 1 or draft.servings > 1000 {
        return Outcome(ok=False, error="A recipe makes between 1 and 1000 servings.");
    }
    for line in draft.lines {
        if line.name.strip() == "" {
            return Outcome(ok=False, error="Every ingredient needs a name.");
        }
        if line.qty <= 0.0 {
            return Outcome(ok=False, error=f"Give {line.name} an amount more than zero.");
        }
        if line.kind == "recipe" and find_recipe(line.match_id) is None {
            return Outcome(ok=False, error=f"{line.name} is no longer among your recipes.");
        }
        if line.kind == "ingredient"
            and line.match_id != ""
            and find_ingredient(line.match_id) is None
        {
            return Outcome(ok=False, error=f"{line.name} is no longer in your larder.");
        }
        if line.kind == "ingredient" and line.match_id == "" {
            if line.unit not in UNITS {
                return Outcome(ok=False, error=f"{line.name} needs a unit: g, ml or piece.");
            }
            if line.price < 0.0 {
                return Outcome(ok=False, error=f"{line.name} can't have a negative price.");
            }
        }
    }
    made = root ++> Recipe(
        name=name,
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    for line in draft.lines {
        if line.kind == "recipe" {
            sub = find_recipe(line.match_id);
            if sub is not None {
                made +>:UsesRecipe(servings=line.qty + recipe_servings(made, sub)):+> sub;
            }
            continue;
        }
        ing = find_ingredient(line.match_id)
            if line.match_id != ""
            else ingredient_named(line.name);
        if ing is None {
            ing = root ++> Ingredient(
                name=line.name.strip(),
                unit=line.unit,
                price=line.price,
                allergens=[a for a in ALLERGENS if a in line.allergens],
            );
        }
        before = ingredient_qty(made, ing);
        made del ->:UsesIngredient:-> ing;
        made +>:UsesIngredient(qty=before + line.qty):+> ing;
    }
    return Outcome(id=jid(made));
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult {
    r = find_recipe(recipe_id);
    if r is None {
        return SubstituteResult(
            ok=False, error="That recipe is no longer in your larder.", allergen=allergen
        );
    }
    if allergen not in ALLERGENS {
        return SubstituteResult(
            ok=False, error="Pick one of the listed allergens.", allergen=allergen
        );
    }
    culprits: list[str] = [];
    where: dict[str, str] = {};
    for t in trace_allergens(r) {
        if t.allergen == allergen {
            for s in t.sources {
                for leaf in s.ingredients {
                    if leaf not in culprits {
                        culprits.append(leaf);
                        where[leaf] = "" if s.kind == "ingredient" else s.name;
                    }
                }
            }
        }
    }
    if not culprits {
        return SubstituteResult(
            ok=False, error=f"{r.name} has no {allergen} in it.", allergen=allergen
        );
    }
    described = [c + (f" (in {where[c]})" if where[c] != "" else "") for c in culprits];
    context = [u.name for u in [r ->:UsesIngredient:->]] + [u.name for u in [r ->:UsesRecipe:->]];
    try {
        answer = suggest_swaps(r.name, allergen, described, context);
    } except ByError as e {
        print("suggest_substitutes: the model failed:", e);
        return SubstituteResult(ok=False, error=friendly(e), allergen=allergen);
    }
    out: list[Substitute] = [];
    for swap in answer.swaps {
        named = [
            c
            for c in culprits
            if c.lower() == swap.ingredient.strip().lower()
                or swap.ingredient.lower().startswith(c.lower())
        ];
        original = named[0] if named else swap.ingredient.strip();
        out.append(
            Substitute(
                ingredient=original,
                through=where.get(original, ""),
                suggestion=swap.substitute.strip(),
                reason=swap.reason.strip(),
            ),
        );
    }
    if not out {
        return SubstituteResult(
            ok=False, error="The AI had no suggestion this time. Try again.", allergen=allergen
        );
    }
    return SubstituteResult(allergen=allergen, suggestions=out);
}
