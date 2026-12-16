impl ai_trouble(e: Exception) -> str {
    said = str(e);
    if "OPENAI_API_KEY" in said or "401" in said {
        return "The AI service refused the request (check the server's API key).";
    }
    if "can't be reached" in said or "timed out" in said {
        return "The AI service didn't answer in time. Check the connection and try again.";
    }
    if "doesn't fit" in said {
        return "The AI gave an answer Larder couldn't read. Try again.";
    }
    return "The AI couldn't do that just now. Try again in a moment.";
}

impl draft_from_text(text: str) -> DraftReply {
    if len(text.strip()) < 20 {
        return DraftReply(ok=False, error="Paste a whole recipe: its ingredients and its steps.");
    }
    have = [root --> [?:Ingredient]];
    try {
        got = read_recipe(text[:12000], [LarderEntry(name=i.name, unit=i.unit) for i in have]);
    } except ByError as e {
        print("draft_from_text:", e);
        return DraftReply(ok=False, error=ai_trouble(e));
    }
    items: list[DraftItem] = [];
    for it in got.items {
        wanted = it.larder_name.strip().lower();
        plain = it.name.strip().lower();
        same = [i for i in have if i.name.lower() == wanted or i.name.lower() == plain];
        if same {
            ing = same[0];
            items.append(
                DraftItem(
                    name=ing.name,
                    quantity=it.quantity,
                    unit=ing.unit,
                    ingredient_id=jid(ing),
                    price=ing.price,
                    allergens=list(ing.allergens),
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=it.name.strip(),
                    quantity=it.quantity if it.quantity > 0 else 1.0,
                    unit=it.unit if it.unit in UNITS else "g",
                    price=it.price_per_unit if it.price_per_unit >= 0 else 0.0,
                    allergens=[a for a in ALLERGENS if a in [x.lower() for x in it.allergens]],
                ),
            );
        }
    }
    servings = got.servings if got.servings > 0 else 4;
    return DraftReply(
        ok=True,
        draft=Draft(
            name=got.name.strip(),
            servings=servings,
            steps=[s.strip() for s in got.steps if s.strip() != ""],
            items=items,
        ),
    );
}

impl save_draft(draft: Draft) -> Outcome {
    if len(draft.items) == 0 {
        return Outcome(ok=False, error="The recipe has no ingredients.");
    }
    for it in draft.items {
        if it.quantity <= 0 {
            return Outcome(
                ok=False, error=f"Give {it.name or 'every ingredient'} a quantity more than 0."
            );
        }
        if it.ingredient_id == "" {
            wrong = check_ingredient(it.name, it.unit, it.price, it.allergens);
            if wrong != "" {
                return Outcome(ok=False, error=f"{it.name or 'A new ingredient'}: {wrong}");
            }
        } elif own_ingredient(it.ingredient_id) is None {
            return Outcome(ok=False, error=f"{it.name} isn't in your larder any more.");
        }
    }
    made = save_recipe("", draft.name, draft.servings, draft.steps);
    if not made.ok {
        return made;
    }
    totals: dict[str, float] = {};
    for it in draft.items {
        key = it.ingredient_id;
        if key == "" {
            known = [
                i
                for i in [root --> [?:Ingredient]]
                if i.name.lower() == it.name.strip().lower()
            ];
            if known {
                key = jid(known[0]);
            } else {
                key = save_ingredient("", it.name, it.unit, it.price, it.allergens).id;
            }
        }
        totals[key] = totals.get(key, 0.0) + it.quantity;
    }
    for (key, qty) in totals.items() {
        add_use(made.id, key, qty);
    }
    return made;
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SuggestionReply {
    r = own_recipe(recipe_id);
    if r is None {
        return SuggestionReply(ok=False, error="That recipe isn't yours.");
    }
    if allergen not in ALLERGENS {
        return SuggestionReply(ok=False, error="Pick one of the allergens Larder knows.");
    }
    trails: dict[str, list[list[str]]] = {};
    allergen_trails(r, [], trails);
    found = [" › ".join(t) for t in trails.get(allergen, [])];
    if not found {
        return SuggestionReply(
            ok=True, allergen=allergen, error=f"{r.name} contains no {allergen}."
        );
    }
    try {
        swaps = suggest_swaps(r.name, allergen, found);
    } except ByError as e {
        print("suggest_substitutes:", e);
        return SuggestionReply(ok=False, allergen=allergen, sources=found, error=ai_trouble(e));
    }
    return SuggestionReply(
        ok=True,
        allergen=allergen,
        sources=found,
        items=[
            Suggestion(ingredient=s.ingredient, substitute=s.substitute, reason=s.reason)
            for s in swaps
        ],
    );
}
