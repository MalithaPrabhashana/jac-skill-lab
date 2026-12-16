impl draft_item(item: ReadItem) -> DraftItem {
    allergens = [a.name.lower() for a in item.allergens];
    if item.recipe_match != "" {
        r = recipe_named(item.recipe_match);
        if r is not None {
            return DraftItem(
                original=item.original,
                name=r.name,
                kind="recipe",
                target=jid(r),
                qty=item.quantity,
                unit="servings",
            );
        }
    }
    found = ingredient_named(item.larder_match) if item.larder_match != "" else None;
    if found is None {
        found = ingredient_named(item.name);
    }
    if found is not None {
        return DraftItem(
            original=item.original,
            name=found.name,
            kind="ingredient",
            target=jid(found),
            qty=item.quantity,
            unit=found.unit,
            price=found.price,
            allergens=list(found.allergens),
        );
    }
    unit = item.unit.name.lower();
    return DraftItem(
        original=item.original,
        name=item.name,
        kind="new",
        qty=item.quantity,
        unit=unit if unit in UNITS else "g",
        price=max(item.price_per_unit, 0.0),
        allergens=[a for a in ALLERGENS if a in allergens],
    );
}

impl ai_problem(e: Exception) -> str {
    said = str(e);
    if "OPENAI_API_KEY" in said or "401" in said {
        return "The AI service isn't set up on this server (its API key is missing or was refused).";
    }
    if "can't be reached" in said or "Connection refused" in said {
        return "Couldn't reach the AI service. Check the connection and try again.";
    }
    if "429" in said {
        return "The AI service is busy right now. Wait a moment and try again.";
    }
    if "timed out" in said or "timeout" in said.lower() {
        return "The AI took too long to answer.";
    }
    return "The AI couldn't answer this time" + (f": {said[:200]}" if said else ".");
}

impl read_pasted(text: str) -> DraftReply {
    if text.strip() == "" {
        raise RemoteRejected(detail="Paste a recipe first.");
    }
    larder = [f"{i.name} ({i.unit})" for i in ingredients()];
    names = [r.name for r in recipes()];
    try {
        got = read_recipe(text[:12000], larder, names);
        items = [draft_item(i) for i in got.items if i.quantity > 0 and i.name.strip() != ""];
        return DraftReply(
            draft=Draft(
                name=got.name.strip() or "Untitled recipe",
                servings=max(got.servings, 1),
                steps=[s.strip() for s in got.steps if s.strip() != ""],
                items=items,
            ),
        );
    } except ByError as e {
        return DraftReply(error=ai_problem(e));
    } except Exception as e {
        return DraftReply(error=ai_problem(e));
    }
}

impl save_draft(draft: Draft) -> RecipeView {
    check_recipe(draft.name, draft.servings);
    if recipe_named(draft.name) is not None {
        raise RemoteRejected(detail=f"You already have a recipe called {draft.name.strip()}.");
    }
    for item in draft.items {
        if not item.qty > 0 {
            raise RemoteRejected(detail=f"{item.name or 'An item'} needs a quantity above zero.");
        }
        if item.kind == "new" {
            check_ingredient(item.name, item.unit, item.price);
        } elif item.kind == "ingredient" {
            find_ingredient(item.target);
        } elif item.kind == "recipe" {
            find_recipe(item.target);
        } else {
            raise RemoteRejected(detail="An item is neither an ingredient nor a recipe.");
        }
    }
    made = root ++> Recipe(
        name=draft.name.strip(),
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    for item in draft.items {
        if item.kind == "recipe" {
            used = find_recipe(item.target);
            again = [edge made ->:Includes:-> used];
            if len(again) > 0 {
                again[0].servings += item.qty;
            } else {
                made +>:Includes(servings=item.qty):+> used;
            }
            continue;
        }
        i: Ingredient | None = None;
        if item.kind == "ingredient" {
            i = find_ingredient(item.target);
        } else {
            i = ingredient_named(item.name);
            if i is None {
                i = root ++> Ingredient(
                    name=item.name.strip(),
                    unit=item.unit,
                    price=item.price,
                    allergens=clean_allergens(item.allergens),
                );
            }
        }
        if i is not None {
            kept = [edge made ->:Needs:-> i];
            if len(kept) > 0 {
                kept[0].qty += item.qty;
            } else {
                made +>:Needs(qty=item.qty):+> i;
            }
        }
    }
    return recipe_view(made);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SuggestionReply {
    if allergen not in ALLERGENS {
        raise RemoteRejected(detail="Pick one of the six allergens.");
    }
    r = find_recipe(recipe_id);
    totals = rollup(r);
    paths = totals.traces[jid(r)].get(allergen, []);
    if len(paths) == 0 {
        return SuggestionReply(allergen=allergen, error=f"{r.name} has no {allergen} in it.");
    }
    culprits: list[str] = [];
    split: dict[str, list[str]] = {};
    for p in paths {
        parts = p.split(" › ");
        through = parts[-2] if len(parts) > 1 else "";
        label = parts[-1] + (f" (in {through})" if through != "" else "");
        if label not in split {
            culprits.append(label);
            split[label] = [parts[-1], through];
        }
    }
    try {
        swaps = find_swaps(r.name, allergen, culprits, list(r.steps));
        return SuggestionReply(
            allergen=allergen,
            suggestions=[
                Suggestion(
                    ingredient=split.get(s.ingredient, [s.ingredient, ""])[0],
                    via=split.get(s.ingredient, [s.ingredient, ""])[1],
                    substitute=s.substitute,
                    reason=s.reason,
                )
                for s in swaps
            ],
        );
    } except ByError as e {
        return SuggestionReply(allergen=allergen, error=ai_problem(e));
    } except Exception as e {
        return SuggestionReply(allergen=allergen, error=ai_problem(e));
    }
}
