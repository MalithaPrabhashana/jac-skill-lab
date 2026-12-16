impl friendly(e: Exception) -> str {
    text = str(e);
    low = text.lower();
    if "api_key" in low or "401" in low or "unauthorized" in low {
        return "The AI service refused the request: its API key is missing or invalid.";
    }
    if "timed out" in low or "timeout" in low {
        return "The AI service took too long to answer.";
    }
    if "429" in low or "rate" in low {
        return "The AI service is busy right now.";
    }
    if "doesn't fit" in low or "decode" in low {
        return "The AI's answer couldn't be read.";
    }
    return "The AI service couldn't answer.";
}

impl draft_from(read: ReadRecipe) -> RecipeDraft {
    ingredients = [root --> [?:Ingredient]];
    recipes = [root --> [?:Recipe]];
    items: list[DraftItem] = [];
    for it in read.items {
        kind = "new";
        target = "";
        shown = it.name.strip();
        unit = it.unit.strip().lower();
        if it.recipe_match.strip() != "" {
            for r in recipes {
                if r.name.lower() == it.recipe_match.strip().lower() {
                    kind = "recipe";
                    target = jid(r);
                    shown = r.name;
                    unit = "servings";
                }
            }
        }
        if kind == "new" {
            wanted = (it.larder_match.strip() or it.name.strip()).lower();
            for ing in ingredients {
                if ing.name.lower() == wanted {
                    kind = "ingredient";
                    target = jid(ing);
                    shown = ing.name;
                    unit = ing.unit;
                }
            }
        }
        if kind == "new" and unit not in UNITS {
            unit = "g";
        }
        items.append(
            DraftItem(
                name=shown,
                quantity=it.quantity if it.quantity > 0 else 1.0,
                unit=unit,
                kind=kind,
                target_id=target,
                price=max(it.price_per_unit, 0.0),
                allergens=clean_allergens(it.allergens),
                source=it.text.strip(),
            ),
        );
    }
    return RecipeDraft(
        name=read.name.strip(),
        servings=max(read.servings, 1),
        steps=clean_steps(read.steps),
        items=items,
    );
}

impl parse_recipe(text: str) -> DraftResult {
    if len(text.strip()) < 20 {
        return DraftResult(ok=False, error="Paste a whole recipe: its ingredients and its method.");
    }
    if len(text) > 20000 {
        return DraftResult(
            ok=False, error="That's too long for one recipe. Paste just the one recipe."
        );
    }
    larder = [f"{i.name} ({i.unit})" for i in [root --> [?:Ingredient]]];
    recipes = [r.name for r in [root --> [?:Recipe]]];
    try {
        read = read_recipe(text, larder, recipes);
        return DraftResult(ok=True, draft=draft_from(read));
    } except ByError as e {
        print("parse_recipe:", e);
        return DraftResult(ok=False, error=friendly(e));
    } except Exception as e {
        print("parse_recipe:", e);
        return DraftResult(ok=False, error=friendly(e));
    }
}

impl save_draft(draft: RecipeDraft) -> Outcome {
    problem = check_recipe(draft.name, draft.servings, "");
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if len(draft.items) == 0 {
        return Outcome(ok=False, error="The recipe uses nothing yet: keep at least one item.");
    }
    for it in draft.items {
        if it.quantity <= 0 {
            return Outcome(
                ok=False, error=f"{it.name or 'An item'} needs a quantity more than zero."
            );
        }
        if it.kind == "new" {
            if it.name.strip() == "" {
                return Outcome(ok=False, error="Every new ingredient needs a name.");
            }
            if it.unit not in UNITS {
                return Outcome(ok=False, error=f"{it.name} needs a unit: g, ml or piece.");
            }
            if it.price < 0 {
                return Outcome(ok=False, error=f"{it.name} can't have a negative price.");
            }
        } elif it.kind == "ingredient" {
            if find_ingredient(it.target_id) is None {
                return Outcome(ok=False, error=f"{it.name} isn't in your larder any more.");
            }
        } elif it.kind == "recipe" {
            if find_recipe(it.target_id) is None {
                return Outcome(ok=False, error=f"{it.name} isn't one of your recipes any more.");
            }
        } else {
            return Outcome(ok=False, error=f"{it.name} must be an ingredient or a recipe.");
        }
    }
    r = root ++> Recipe(
        name=draft.name.strip(), servings=draft.servings, steps=clean_steps(draft.steps)
    );
    rid = jid(r);
    for it in draft.items {
        if it.kind == "recipe" {
            add_use(rid, "recipe", it.target_id, it.quantity);
            continue;
        }
        target = it.target_id;
        if it.kind == "new" {
            for ing in [root --> [?:Ingredient]] {
                if ing.name.lower() == it.name.strip().lower() {
                    target = jid(ing);
                }
            }
            if target == "" {
                made = root ++> Ingredient(
                    name=it.name.strip(),
                    unit=it.unit,
                    price=it.price,
                    allergens=clean_allergens(it.allergens),
                );
                target = jid(made);
            }
        }
        add_use(rid, "ingredient", target, it.quantity);
    }
    return Outcome(ok=True, id=rid);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult {
    r = find_recipe(recipe_id);
    if r is None {
        return SubstituteResult(
            ok=False, error="That recipe isn't one of yours.", allergen=allergen
        );
    }
    if allergen not in ALLERGENS {
        return SubstituteResult(
            ok=False, error="Pick one of the listed allergens.", allergen=allergen
        );
    }
    out: dict[str, list[list[str]]] = {};
    allergen_paths(r, [], out);
    if allergen not in out {
        return SubstituteResult(
            ok=False, error=f"{r.name} doesn't contain {allergen}.", allergen=allergen
        );
    }
    found: list[str] = [];
    for p in out[allergen] {
        line = p[-1] + (f" (in {p[-2]})" if len(p) > 1 else f" (in {r.name})");
        if line not in found {
            found.append(line);
        }
    }
    try {
        plan = find_swaps(r.name, allergen, found, r.steps);
        ideas = [
            Suggestion(ingredient=i.ingredient, substitute=i.substitute, reason=i.reason)
            for i in plan.ideas
        ];
        if len(ideas) == 0 {
            return SubstituteResult(
                ok=False,
                error="The AI didn't suggest anything this time.",
                allergen=allergen,
                ingredients=found,
            );
        }
        return SubstituteResult(ok=True, allergen=allergen, ingredients=found, suggestions=ideas);
    } except ByError as e {
        print("suggest_substitutes:", e);
        return SubstituteResult(ok=False, error=friendly(e), allergen=allergen, ingredients=found);
    } except Exception as e {
        print("suggest_substitutes:", e);
        return SubstituteResult(ok=False, error=friendly(e), allergen=allergen, ingredients=found);
    }
}
