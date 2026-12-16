impl ai_trouble(e: Exception) -> str {
    said = str(e);
    low = said.lower();
    if "api_key" in low or "isn't set" in low or "401" in low {
        return "The AI service isn't available: this server has no working API key.";
    }
    if "timed out" in low or "timeout" in low {
        return "The AI took too long to answer.";
    }
    if "429" in low or "rate" in low {
        return "The AI service is busy right now.";
    }
    if "doesn't fit" in low {
        return "The AI's answer didn't make sense as a recipe.";
    }
    if len(said) > 180 {
        said = said[:180] + "…";
    }
    return "The AI service failed: " + said;
}

impl to_draft(read: ReadRecipe) -> Draft {
    items: list[DraftItem] = [];
    for it in read.items {
        name = it.name.strip();
        if name == "" {
            continue;
        }
        wanted = it.larder_name.strip() if it.larder_name.strip() != "" else name;
        qty = it.quantity if it.quantity > 0.0 else 1.0;
        qty = round(qty, 1) if qty >= 10.0 else round(qty, 2);
        if qty <= 0.0 {
            qty = 0.01;
        }
        sub = recipe_called(wanted) if it.is_recipe else None;
        if sub is not None {
            items.append(
                DraftItem(
                    name=sub.name,
                    qty=qty,
                    unit="servings",
                    said=it.said,
                    match_kind="recipe",
                    match_id=jid(sub),
                    price=0.0,
                    allergens=[],
                ),
            );
            continue;
        }
        have = ingredient_called(wanted);
        if have is None {
            have = ingredient_called(name);
        }
        if have is not None {
            items.append(
                DraftItem(
                    name=have.name,
                    qty=qty,
                    unit=have.unit,
                    said=it.said,
                    match_kind="ingredient",
                    match_id=jid(have),
                    price=have.price,
                    allergens=have.allergens,
                ),
            );
            continue;
        }
        unit = it.unit if it.unit in UNITS else "g";
        items.append(
            DraftItem(
                name=name[:80],
                qty=qty,
                unit=unit,
                said=it.said,
                match_kind="new",
                match_id="",
                price=max(it.price_per_unit, 0.0),
                allergens=clean_allergens([a.lower().strip() for a in it.allergens]),
            ),
        );
    }
    servings = read.servings if read.servings >= 1 and read.servings <= 1000 else 4;
    return Draft(
        name=read.name.strip()[:100], servings=servings, steps=clean_steps(read.steps), items=items
    );
}

impl draft_problem(d: Draft) -> str {
    problem = recipe_problem(d.name, d.servings, "");
    if problem != "" {
        return problem;
    }
    if len(d.items) == 0 {
        return "The recipe uses nothing yet: keep at least one ingredient.";
    }
    for it in d.items {
        if it.qty <= 0.0 {
            return f"Give {it.name or 'every item'} a quantity above 0.";
        }
        if it.match_kind == "ingredient" {
            if find_ingredient(it.match_id) is None {
                return f"{it.name} is no longer in your larder.";
            }
        } elif it.match_kind == "recipe" {
            if find_recipe(it.match_id) is None {
                return f"The recipe {it.name} no longer exists.";
            }
        } elif it.match_kind == "new" {
            if ingredient_called(it.name) is None {
                trouble = ingredient_problem(it.name, it.unit, it.price, it.allergens, "");
                if trouble != "" {
                    return f"{it.name or 'A new ingredient'}: {trouble}";
                }
            }
        } else {
            return "Each item is a larder ingredient, a recipe, or a new ingredient.";
        }
    }
    return "";
}

impl parse_recipe(text: str) -> DraftResult {
    pasted = text.strip();
    if len(pasted) < 20 {
        return DraftResult(
            ok=False, error="Paste a whole recipe: its ingredients and its method.", draft=None
        );
    }
    if len(pasted) > 20000 {
        return DraftResult(
            ok=False,
            error="That's too long for one recipe. Paste one recipe at a time.",
            draft=None,
        );
    }
    known = [KnownIngredient(name=i.name, unit=i.unit) for i in my_ingredients()];
    mine = [r.name for r in my_recipes()];
    try {
        read = read_recipe(pasted, known, mine, ALLERGENS);
        drafted = to_draft(read);
        if len(drafted.items) == 0 {
            return DraftResult(
                ok=False,
                error="The AI found no ingredients in that text. Is it a recipe?",
                draft=None,
            );
        }
        return DraftResult(ok=True, error="", draft=drafted);
    } except ByError as e {
        print("parse_recipe:", e);
        return DraftResult(ok=False, error=ai_trouble(e), draft=None);
    } except Exception as e {
        print("parse_recipe failed:", e);
        return DraftResult(ok=False, error=ai_trouble(e), draft=None);
    }
}

impl save_draft(draft: Draft) -> Outcome {
    problem = draft_problem(draft);
    if problem != "" {
        return refused(problem);
    }
    made = root ++> Recipe(
        name=draft.name.strip(), servings=draft.servings, steps=clean_steps(draft.steps)
    );
    added: list[str] = [];
    for it in draft.items {
        if it.match_kind == "recipe" {
            sub = find_recipe(it.match_id);
            if sub is not None {
                existing = [s for s in recipe_uses(made) if jid(s.item) == jid(sub)];
                if len(existing) > 0 {
                    existing[0].link.qty = existing[0].link.qty + it.qty;
                } else {
                    made +>:UsesRecipe(qty=it.qty):+> sub;
                }
            }
            continue;
        }
        item: Ingredient | None = None;
        if it.match_kind == "ingredient" {
            item = find_ingredient(it.match_id);
        } else {
            item = ingredient_called(it.name);
            if item is None {
                item = root ++> Ingredient(
                    name=it.name.strip(),
                    unit=it.unit,
                    price=it.price,
                    allergens=clean_allergens(it.allergens),
                );
                added.append(it.name.strip());
            }
        }
        if item is not None {
            held = [u for u in ingredient_uses(made) if jid(u.item) == jid(item)];
            if len(held) > 0 {
                held[0].link.qty = held[0].link.qty + it.qty;
            } else {
                made +>:UsesIngredient(qty=it.qty):+> item;
            }
        }
    }
    told = f"Saved {made.name}.";
    if len(added) > 0 {
        told = told + " Added to your larder: " + ", ".join(added) + ".";
    }
    return done(jid(made), told);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SwapResult {
    dish = find_recipe(recipe_id);
    if dish is None {
        return SwapResult(
            ok=False,
            error="That recipe is not one of yours.",
            allergen=allergen,
            culprits=[],
            ideas=[],
        );
    }
    if allergen not in ALLERGENS {
        return SwapResult(
            ok=False,
            error="Pick one of the six allergens.",
            allergen=allergen,
            culprits=[],
            ideas=[],
        );
    }
    chains = allergen_chains(dish).get(allergen, []);
    if len(chains) == 0 {
        return SwapResult(
            ok=False,
            error=f"{dish.name} contains no {allergen}.",
            allergen=allergen,
            culprits=[],
            ideas=[],
        );
    }
    seen: dict[str, bool] = {};
    culprits: list[Culprit] = [];
    for c in chains {
        inside = c[-2] if len(c) > 1 else "";
        key = c[-1] + "|" + inside;
        if key not in seen {
            seen[key] = True;
            culprits.append(Culprit(ingredient=c[-1], inside=inside));
        }
    }
    names = sorted({k.ingredient: True for k in culprits}.keys());
    where: dict[str, str] = {};
    for k in culprits {
        if k.inside != "" and k.ingredient not in where {
            where[k.ingredient] = k.inside;
        }
    }
    try {
        swaps = suggest_swaps(dish.name, dish.steps, allergen, culprits);
        ideas = [
            SwapIdea(
                replaces=s.replaces,
                inside=where.get(s.replaces, ""),
                suggestion=s.suggestion,
                amount=s.amount,
                reason=s.reason,
            )
            for s in swaps
            if s.suggestion.strip() != ""
        ];
        if len(ideas) == 0 {
            return SwapResult(
                ok=False,
                error="The AI had no suggestions this time.",
                allergen=allergen,
                culprits=names,
                ideas=[],
            );
        }
        return SwapResult(ok=True, error="", allergen=allergen, culprits=names, ideas=ideas);
    } except ByError as e {
        print("suggest_substitutes:", e);
        return SwapResult(
            ok=False, error=ai_trouble(e), allergen=allergen, culprits=names, ideas=[]
        );
    } except Exception as e {
        print("suggest_substitutes failed:", e);
        return SwapResult(
            ok=False, error=ai_trouble(e), allergen=allergen, culprits=names, ideas=[]
        );
    }
}
