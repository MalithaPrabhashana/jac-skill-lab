impl ai_problem(e: Exception) -> str {
    said = str(e);
    if "OPENAI_API_KEY" in said or "401" in said or "key" in said.lower() {
        return "The AI service refused the request: its API key is missing or wrong. Ask whoever "
            "runs Larder to check it.";
    }
    if "timed out" in said.lower() or "timeout" in said.lower() {
        return "The AI took too long to answer. Please try again.";
    }
    if "429" in said or "rate" in said.lower() {
        return "The AI service is busy right now. Wait a moment and try again.";
    }
    if "doesn't fit" in said or "does not fit" in said {
        return "The AI's answer didn't come out in a usable shape. Please try again.";
    }
    return "The AI couldn't answer just now. Please try again.";
}

impl parse_recipe(text: str) -> DraftResult {
    if text.strip() == "" {
        return DraftResult(ok=False, error="Paste a recipe first.", draft=None);
    }
    if len(text) > 20000 {
        return DraftResult(
            ok=False, error="That text is too long: keep it under 20,000 characters.", draft=None
        );
    }
    larder = [f"{i.name} ({i.unit})" for i in my_ingredients()];
    read: ReadRecipe | None = None;
    try {
        read = read_recipe(text, larder);
    } except ByError as e {
        print("parse_recipe: AI failed:", e);
        return DraftResult(ok=False, error=ai_problem(e), draft=None);
    } except Exception as e {
        print("parse_recipe: failed:", e);
        return DraftResult(ok=False, error=ai_problem(e), draft=None);
    }
    if read is None {
        return DraftResult(ok=False, error="The AI gave no answer. Please try again.", draft=None);
    }
    items: list[DraftItem] = [];
    for it in read.items {
        if it.name.strip() == "" {
            continue;
        }
        found = find_ingredient_named(it.larder_match) if it.larder_match.strip() != "" else None;
        if found is None {
            found = find_ingredient_named(it.name);
        }
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    qty=max(it.quantity, 0.0),
                    unit=found.unit,
                    existing_id=jid(found),
                    price=found.price,
                    allergens=list(found.allergens),
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=it.name.strip()[:80],
                    qty=max(it.quantity, 0.0),
                    unit=it.unit if it.unit in UNITS else "g",
                    existing_id="",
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
    draft = Draft(
        name=read.name.strip()[:100] or "Imported recipe",
        servings=max(1, min(read.servings, 1000)),
        steps=[s.strip() for s in read.steps if s.strip() != ""],
        items=items,
    );
    return DraftResult(ok=True, error="", draft=draft);
}

impl save_draft(draft: Draft) -> Outcome {
    if draft.name.strip() == "" {
        return Outcome(ok=False, error="Give the recipe a name.");
    }
    if draft.servings < 1 or draft.servings > 1000 {
        return Outcome(ok=False, error="Servings must be a whole number from 1 to 1000.");
    }
    if find_recipe_named(draft.name) is not None {
        return Outcome(
            ok=False,
            error=f"You already have a recipe called '{draft.name.strip()}'. Rename this one.",
        );
    }
    for it in draft.items {
        if it.name.strip() == "" {
            return Outcome(ok=False, error="Every ingredient needs a name.");
        }
        if it.qty <= 0 {
            return Outcome(ok=False, error=f"Give '{it.name}' a quantity above 0.");
        }
        if it.existing_id != "" {
            if find_ingredient(it.existing_id) is None {
                return Outcome(
                    ok=False, error=f"'{it.name}' is no longer in your larder. Pick it again."
                );
            }
        } else {
            if it.unit not in UNITS {
                return Outcome(ok=False, error=f"The unit of '{it.name}' must be g, ml or piece.");
            }
            if it.price < 0 {
                return Outcome(ok=False, error=f"The price of '{it.name}' can't be negative.");
            }
        }
    }
    r = root ++> Recipe(
        name=draft.name.strip(),
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    totals: dict[str, float] = {};
    made: dict[str, Ingredient] = {};
    for it in draft.items {
        ing: Ingredient | None = None;
        if it.existing_id != "" {
            ing = find_ingredient(it.existing_id);
        } else {
            ing = find_ingredient_named(it.name);
            if ing is None {
                ing = root ++> Ingredient(
                    name=it.name.strip(),
                    unit=it.unit,
                    price=it.price,
                    allergens=[a for a in ALLERGENS if a in it.allergens],
                );
            }
        }
        if ing is not None {
            k = jid(ing);
            made[k] = ing;
            totals[k] = totals.get(k, 0.0) + it.qty;
        }
    }
    for (k, q) in totals.items() {
        r +>:UsesIngredient(qty=q):+> made[k];
    }
    return Outcome(ok=True, id=jid(r));
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult {
    r = find_recipe(recipe_id);
    if r is None {
        return SubstituteResult(
            ok=False, error="That recipe is not one of yours.", allergen=allergen, items=[]
        );
    }
    if allergen not in ALLERGENS {
        return SubstituteResult(
            ok=False, error="Pick one of the allergens.", allergen=allergen, items=[]
        );
    }
    paths = allergen_paths(r, []).get(allergen, []);
    if len(paths) == 0 {
        return SubstituteResult(
            ok=False, error=f"'{r.name}' contains no {allergen}.", allergen=allergen, items=[]
        );
    }
    where: dict[str, list[str]] = {};
    for p in paths {
        ing = p[-1];
        if ing not in where {
            where[ing] = [];
        }
        trail = " → ".join([r.name] + p);
        if trail not in where[ing] {
            where[ing].append(trail);
        }
    }
    asked = list(where.keys());
    context = [t for trails in where.values() for t in trails];
    got: Suggestions | None = None;
    try {
        got = suggest_for(r.name, list(r.steps), allergen, asked, context);
    } except ByError as e {
        print("suggest_substitutes: AI failed:", e);
        return SubstituteResult(ok=False, error=ai_problem(e), allergen=allergen, items=[]);
    } except Exception as e {
        print("suggest_substitutes: failed:", e);
        return SubstituteResult(ok=False, error=ai_problem(e), allergen=allergen, items=[]);
    }
    if got is None or len(got.items) == 0 {
        return SubstituteResult(
            ok=False,
            error="The AI gave no suggestions. Please try again.",
            allergen=allergen,
            items=[],
        );
    }
    out: list[Substitute] = [];
    for s in got.items {
        name = s.ingredient.strip().split(" (")[0].strip();
        trails = where.get(name, []);
        if len(trails) == 0 {
            for (k, v) in where.items() {
                if k.lower() == name.lower() {
                    name = k;
                    trails = v;
                }
            }
        }
        out.append(
            Substitute(
                ingredient=name,
                path="; ".join(trails),
                substitute=s.substitute.strip(),
                reason=s.reason.strip(),
            ),
        );
    }
    return SubstituteResult(ok=True, error="", allergen=allergen, items=out);
}
