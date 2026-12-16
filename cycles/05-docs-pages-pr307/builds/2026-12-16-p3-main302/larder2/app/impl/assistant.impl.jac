impl ai_trouble(e: Exception) -> str {
    text = str(e);
    if "OPENAI_API_KEY" in text or "401" in text or "api key" in text.lower() {
        return "The AI service refused the request: its API key is missing or wrong.";
    }
    if "timed out" in text.lower() or "timeout" in text.lower() {
        return "The AI service took too long to answer.";
    }
    if "429" in text {
        return "The AI service is busy right now.";
    }
    return "The AI service couldn't answer: " + text[:200];
}

impl draft_from(read: ReadRecipe) -> Draft {
    items: list[DraftItem] = [];
    for it in read.items {
        wanted = it.existing if it.existing.strip() != "" else it.name;
        qty = qty_text(it.quantity);
        found_recipe = recipe_named(wanted) if it.kind == "recipe" else None;
        if found_recipe is None
            and ingredient_named(wanted) is None
            and ingredient_named(it.name) is None
        {
            found_recipe = recipe_named(wanted) or recipe_named(it.name);
        }
        if found_recipe is not None {
            items.append(
                DraftItem(
                    name=found_recipe.name,
                    link="r:" + jid(found_recipe),
                    qty=qty,
                    unit="servings",
                    note=(
                        f"Your recipe {found_recipe.name}"
                            if it.kind == "recipe"
                            else f"Your recipe {found_recipe.name}: check the servings"
                    ),
                ),
            );
            continue;
        }
        found = ingredient_named(wanted);
        if found is None and it.existing.strip() != "" {
            found = ingredient_named(it.name);
        }
        if found is not None {
            items.append(
                DraftItem(
                    name=found.name,
                    link="i:" + jid(found),
                    qty=qty,
                    unit=found.unit,
                    price=str(found.price),
                    allergens=[a for a in ALLERGENS if a in found.allergens],
                    note=f"In your larder as {found.name}",
                ),
            );
            continue;
        }
        unit = it.unit if it.unit in UNITS else "piece";
        if it.kind == "recipe" {
            unit = "piece";
        }
        items.append(
            DraftItem(
                name=it.name.strip(),
                link="",
                qty=qty,
                unit=unit,
                price=str(round(max(it.price_per_unit, 0.0), 5)),
                allergens=[a for a in ALLERGENS if a in [x.lower().strip() for x in it.allergens]],
                note="New to your larder",
            ),
        );
    }
    return Draft(
        name=read.name.strip(),
        servings=max(read.servings, 1),
        steps=[s.strip() for s in read.steps if s.strip() != ""],
        items=items,
    );
}

impl import_recipe(text: str) -> DraftResult {
    if text.strip() == "" {
        return DraftResult(ok=False, error="Paste a recipe first.");
    }
    if len(text) > 20000 {
        return DraftResult(ok=False, error="That text is too long; paste one recipe at a time.");
    }
    larder = [f"{i.name} ({i.unit})" for i in [root --> [?:Ingredient]]];
    mine = [f"{r.name} (makes {r.servings} servings)" for r in [root --> [?:Recipe]]];
    try {
        read = read_recipe(text, larder, mine);
        if len(read.items) == 0 {
            return DraftResult(
                ok=False,
                error="The AI found no ingredients in that text. Check it is a recipe and try "
                    "again.",
            );
        }
        return DraftResult(ok=True, draft=draft_from(read));
    } except ByError as e {
        return DraftResult(ok=False, error=ai_trouble(e));
    } except Exception as e {
        return DraftResult(ok=False, error=ai_trouble(e));
    }
}

impl parse_amount(text: str, what: str) -> float {
    try {
        v = float(text.strip());
    } except ValueError {
        raise ValueError(f"The quantity of {what} must be a number.");
    }
    if v <= 0.0 {
        raise ValueError(f"The quantity of {what} must be more than zero.");
    }
    return v;
}

impl parse_price(text: str, what: str) -> float {
    try {
        v = float(text.strip() or "0");
    } except ValueError {
        raise ValueError(f"The price of {what} must be a number.");
    }
    if v < 0.0 {
        raise ValueError(f"The price of {what} can't be below zero.");
    }
    return v;
}

impl save_draft(draft: Draft) -> Outcome {
    problem = check_recipe("", draft.name, draft.servings);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if len(draft.items) == 0 {
        return Outcome(ok=False, error="The recipe uses nothing yet. Add at least one line.");
    }
    planned_ings: list[tuple[Ingredient, float]] = [];
    planned_recipes: list[tuple[Recipe, float]] = [];
    fresh: list[DraftItem] = [];
    try {
        for it in draft.items {
            label = it.name.strip() or "an unnamed line";
            amount = parse_amount(it.qty, label);
            if it.link.startswith("r:") {
                r = find_recipe(it.link[2:]);
                if r is None {
                    return Outcome(ok=False, error=f"{label} is no longer in your recipes.");
                }
                planned_recipes.append((r, amount));
            } elif it.link.startswith("i:") {
                i = find_ingredient(it.link[2:]);
                if i is None {
                    return Outcome(ok=False, error=f"{label} is no longer in your larder.");
                }
                planned_ings.append((i, amount));
            } else {
                trouble = check_ingredient(
                    it.name, it.unit, parse_price(it.price, label), it.allergens
                );
                if trouble != "" {
                    return Outcome(ok=False, error=f"{label}: {trouble}");
                }
                fresh.append(it);
            }
        }
    } except ValueError as e {
        return Outcome(ok=False, error=str(e));
    }
    made = root ++> Recipe(
        name=draft.name.strip(),
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    for it in fresh {
        i = ingredient_named(it.name);
        if i is None {
            i = root ++> Ingredient(
                name=it.name.strip(),
                unit=it.unit,
                price=parse_price(it.price, it.name),
                allergens=[a for a in ALLERGENS if a in it.allergens],
            );
        }
        planned_ings.append((i, parse_amount(it.qty, it.name)));
    }
    for (i, amount) in planned_ings {
        held = [edge made ->:UsesIngredient:-> i];
        if len(held) > 0 {
            held[0].qty = held[0].qty + amount;
        } else {
            made +>:UsesIngredient(qty=amount):+> i;
        }
    }
    for (r, amount) in planned_recipes {
        kept = [edge made ->:UsesRecipe:-> r];
        if len(kept) > 0 {
            kept[0].servings = kept[0].servings + amount;
        } else {
            made +>:UsesRecipe(servings=amount):+> r;
        }
    }
    return Outcome(ok=True, id=jid(made));
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult {
    r = find_recipe(recipe_id);
    if r is None {
        return SubstituteResult(ok=False, error="That recipe is not in your collection.");
    }
    if allergen not in ALLERGENS {
        return SubstituteResult(ok=False, error="Pick one of the allergens Larder knows.");
    }
    paths = allergen_paths(r).get(allergen, []);
    if len(paths) == 0 {
        return SubstituteResult(
            ok=False, error=f"{r.name} has no {allergen} in it.", allergen=allergen
        );
    }
    brought: list[str] = [];
    described: list[str] = [];
    for p in paths {
        ing = p[-1];
        where = (" (in " + p[-2] + ")") if len(p) > 1 else "";
        if ing not in brought {
            brought.append(ing);
        }
        if ing + where not in described {
            described.append(ing + where);
        }
    }
    try {
        got = suggest_swaps(r.name, allergen, described, r.steps);
        items = [
            Substitute(ingredient=s.ingredient, suggestion=s.substitute, reason=s.reason)
            for s in got.swaps
        ];
        if len(items) == 0 {
            return SubstituteResult(
                ok=False,
                error="The AI had no suggestions this time.",
                allergen=allergen,
                brought_by=brought,
            );
        }
        return SubstituteResult(ok=True, allergen=allergen, brought_by=brought, items=items);
    } except ByError as e {
        return SubstituteResult(
            ok=False, error=ai_trouble(e), allergen=allergen, brought_by=brought
        );
    } except Exception as e {
        return SubstituteResult(
            ok=False, error=ai_trouble(e), allergen=allergen, brought_by=brought
        );
    }
}
