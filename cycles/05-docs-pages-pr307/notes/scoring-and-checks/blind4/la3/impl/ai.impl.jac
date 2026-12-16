impl draft_from(read: ReadRecipe) -> Draft {
    items: list[DraftItem] = [];
    for it in read.items {
        wanted = it.matches.strip() if it.matches.strip() != "" else it.name;
        qty = max(it.quantity, 0.0);
        i = ingredient_named(wanted);
        if i is None and wanted != it.name {
            i = ingredient_named(it.name);
        }
        if i is not None {
            items.append(
                DraftItem(
                    name=i.name,
                    kind="ingredient",
                    existing_id=jid(i),
                    quantity=qty,
                    unit=i.unit,
                    price=i.price,
                    allergens=[a for a in ALLERGENS if a in i.allergens],
                ),
            );
            continue;
        }
        r = recipe_named(wanted);
        if r is None and wanted != it.name {
            r = recipe_named(it.name);
        }
        if r is not None {
            items.append(
                DraftItem(
                    name=r.name,
                    kind="recipe",
                    existing_id=jid(r),
                    quantity=qty if it.unit.strip().lower() == "servings" and qty > 0 else 1.0,
                    unit="servings",
                ),
            );
            continue;
        }
        unit = it.unit.strip().lower();
        items.append(
            DraftItem(
                name=it.name.strip()[:1].upper() + it.name.strip()[1:],
                kind="ingredient",
                existing_id="",
                quantity=qty,
                unit=unit if unit in UNITS else "g",
                price=round(max(it.price_guess, 0.0), 5),
                allergens=[a for a in ALLERGENS if a in [x.strip().lower() for x in it.allergens]],
            ),
        );
    }
    steps = [s.strip() for s in read.steps if s.strip() != ""];
    return Draft(name=read.name.strip(), servings=max(read.servings, 1), steps=steps, items=items);
}

impl import_problem(draft: Draft) -> str {
    problem = recipe_problem(draft.name, draft.servings, draft.steps);
    if problem != "" {
        return problem;
    }
    if recipe_named(draft.name) is not None {
        return f"You already have a recipe called '{draft.name.strip()}': give this one another "
            f"name.";
    }
    seen: set[str] = set();
    for it in draft.items {
        if it.quantity <= 0 {
            return f"Give {it.name or 'every item'} a quantity more than zero.";
        }
        key = it.existing_id if it.existing_id != "" else "new:" + it.name.strip().lower();
        if key in seen {
            return f"{it.name} is listed twice: merge the two lines.";
        }
        seen.add(key);
        if it.existing_id != "" {
            if it.kind == "recipe" {
                if my_recipe(it.existing_id) is None {
                    return f"{it.name} is not one of your recipes any more.";
                }
            } elif my_ingredient(it.existing_id) is None {
                return f"{it.name} is not in your larder any more.";
            }
            continue;
        }
        bad = ingredient_problem(it.name, it.unit, it.price, it.allergens);
        if bad != "" {
            return f"{it.name or 'A new ingredient'}: {bad}";
        }
    }
    return "";
}

impl read_pasted(text: str) -> DraftResult {
    if len(text.strip()) < 20 {
        return DraftResult(ok=False, error="Paste a whole recipe: its ingredients and its steps.");
    }
    if len(text) > 20000 {
        return DraftResult(
            ok=False, error="That's too long for one recipe: paste just the one you want."
        );
    }
    larder = [f"{i.name} ({i.unit})" for i in [root --> [?:Ingredient]]];
    mine = [f"{r.name} (makes {r.servings} servings)" for r in [root --> [?:Recipe]]];
    try {
        read = read_recipe(text, larder, mine);
        draft = draft_from(read);
        if len(draft.items) == 0 {
            return DraftResult(
                ok=False,
                error="The AI found no ingredients in that text. Check it is a recipe and try "
                    "again.",
            );
        }
        return DraftResult(ok=True, draft=draft);
    } except ByError as e {
        print("read_pasted failed:", e);
        return DraftResult(
            ok=False, error="The AI couldn't read that recipe right now. " + short_reason(str(e))
        );
    }
}

impl save_draft(draft: Draft) -> Outcome {
    problem = import_problem(draft);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    made = root ++> Recipe(
        name=draft.name.strip(),
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    for it in draft.items {
        if it.kind == "recipe" and it.existing_id != "" {
            sub = my_recipe(it.existing_id);
            if sub is not None {
                made +>:UsesRecipe(servings=it.quantity):+> sub;
            }
            continue;
        }
        i = my_ingredient(it.existing_id) if it.existing_id != "" else ingredient_named(it.name);
        if i is None {
            i = root ++> Ingredient(
                name=it.name.strip(),
                unit=it.unit,
                price=it.price,
                allergens=[a for a in ALLERGENS if a in it.allergens],
            );
        }
        made +>:UsesIngredient(quantity=it.quantity):+> i;
    }
    return Outcome(ok=True, id=jid(made));
}

impl substitutes(recipe_id: str, allergen: str) -> SuggestionResult {
    r = my_recipe(recipe_id);
    if r is None {
        return SuggestionResult(ok=False, error="That recipe is not one of yours.");
    }
    if allergen not in ALLERGENS {
        return SuggestionResult(ok=False, error=f"'{allergen}' is not an allergen Larder knows.");
    }
    culprits: list[str] = [];
    for p in allergen_paths(r) {
        if p[0] != allergen {
            continue;
        }
        line = p[-1] + (f" (in {' → '.join(p[1:-1])})" if len(p) > 2 else "");
        if line not in culprits {
            culprits.append(line);
        }
    }
    if len(culprits) == 0 {
        return SuggestionResult(ok=False, error=f"{r.name} has no {allergen} in it.");
    }
    totals: dict[str, float] = {};
    add_ingredients(r, 1.0, totals);
    others: list[str] = [];
    for id in totals.keys() {
        i = jobj(id);
        if isinstance(i, Ingredient) and allergen not in i.allergens {
            others.append(i.name);
        }
    }
    try {
        swaps = suggest_swaps(r.name, allergen, culprits, others);
        return SuggestionResult(
            ok=True,
            suggestions=[
                Suggestion(replaces=s.replaces, substitute=s.substitute, reason=s.reason)
                for s in swaps
            ],
        );
    } except ByError as e {
        print("substitutes failed:", e);
        return SuggestionResult(
            ok=False, error="The AI couldn't suggest substitutes right now. " + short_reason(str(e))
        );
    }
}

impl short_reason(message: str) -> str {
    if "can't be reached" in message or "timed out" in message {
        return "It could not be reached.";
    }
    if "answered 401" in message or "answered 403" in message {
        return "The server's AI key was refused.";
    }
    if "answered 429" in message {
        return "It is busy or out of quota.";
    }
    if "doesn't fit" in message {
        return "Its answer came back garbled.";
    }
    return "Something went wrong on its side.";
}
