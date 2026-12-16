impl tidy_draft(draft: DraftRecipe) -> DraftRecipe {
    items: list[DraftItem] = [];
    for it in draft.items {
        name = " ".join(it.name.split());
        if name == "" {
            continue;
        }
        qty = it.quantity if it.quantity > 0 else 1.0;
        if it.kind == "recipe" {
            sub = find_recipe(name);
            if sub is not None {
                items.append(
                    DraftItem(
                        name=sub.name,
                        kind="recipe",
                        match_id=jid(sub),
                        quantity=qty,
                        unit="servings",
                        price=0.0,
                        allergens=[],
                        note=it.note,
                    ),
                );
                continue;
            }
        }
        known = find_ingredient(name);
        if known is not None {
            items.append(
                DraftItem(
                    name=known.name,
                    kind="ingredient",
                    match_id=jid(known),
                    quantity=qty,
                    unit=known.unit,
                    price=known.price,
                    allergens=list(known.allergens),
                    note=it.note,
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=name[:80],
                    kind="ingredient",
                    match_id="",
                    quantity=qty,
                    unit=it.unit if it.unit in UNITS else "g",
                    price=it.price if it.price >= 0 else 0.0,
                    allergens=[a for a in ALLERGENS if a in it.allergens],
                    note=it.note,
                ),
            );
        }
    }
    servings = draft.servings if draft.servings >= 1 and draft.servings <= 1000 else 4;
    steps = [s.strip() for s in draft.steps if s.strip() != ""];
    title = " ".join(draft.name.split());
    return DraftRecipe(
        name=title[:80] if title != "" else "Pasted recipe",
        servings=servings,
        steps=steps,
        items=items,
    );
}

impl culprits_of(
    r: Recipe, allergen: str, within: str, scale: float, out: list[Culprit], seen: list[str]
) {
    for (e, ing) in zip([edge r ->:UsesIngredient:->], [r ->:UsesIngredient:->]) {
        if allergen in ing.allergens and ing.name not in seen {
            seen.append(ing.name);
            out.append(
                Culprit(ingredient=ing.name, quantity=e.qty * scale, unit=ing.unit, within=within)
            );
        }
    }
    for (link, sub) in zip([edge r ->:UsesRecipe:->], [r ->:UsesRecipe:->]) {
        path = sub.name if within == "" else within + " → " + sub.name;
        culprits_of(sub, allergen, path, scale * link.qty / max(sub.servings, 1), out, seen);
    }
}

impl parse_recipe(text: str) -> ParseResult {
    pasted = text.strip();
    if len(pasted) < 20 {
        return ParseResult(ok=False, error="Paste a whole recipe: its ingredients and its method.");
    }
    if len(pasted) > 20000 {
        return ParseResult(ok=False, error="That is too long. Paste one recipe at a time.");
    }
    larder = [LarderEntry(name=i.name, unit=i.unit) for i in [root --> [?:Ingredient]]];
    recipes = [r.name for r in [root --> [?:Recipe]]];
    try {
        draft = read_recipe(pasted, larder, recipes);
        return ParseResult(ok=True, draft=tidy_draft(draft));
    } except ByError as e {
        print("parse_recipe: the model failed:", e);
        return ParseResult(
            ok=False, error="The AI could not read that recipe right now. Please try again."
        );
    }
}

impl save_draft(draft: DraftRecipe) -> RecipeSummary {
    clean = checked_name(draft.name, "recipe");
    if find_recipe(clean) is not None {
        raise RemoteRejected(
            detail=f"You already have a recipe called {clean}. Give this one another name."
        );
    }
    if draft.servings < 1 or draft.servings > 1000 {
        raise RemoteRejected(detail="Servings must be a whole number from 1 to 1000.");
    }
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="The recipe needs at least one ingredient.");
    }
    for it in draft.items {
        if it.quantity <= 0 {
            raise RemoteRejected(detail=f"Give {it.name} a quantity of more than 0.");
        }
        if it.kind == "recipe" and it.match_id == "" {
            raise RemoteRejected(detail=f"Pick which of your recipes {it.name} is.");
        }
    }
    made = root ++> Recipe(
        name=clean,
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    for it in draft.items {
        if it.kind == "recipe" {
            sub = own_recipe(it.match_id);
            links = [edge made ->:UsesRecipe:-> sub];
            if len(links) > 0 {
                links[0].qty = links[0].qty + it.quantity;
            } else {
                made +>:UsesRecipe(qty=it.quantity):+> sub;
            }
            continue;
        }
        ing: Ingredient | None = None;
        if it.match_id != "" {
            ing = own_ingredient(it.match_id);
        } else {
            name = checked_name(it.name, "ingredient");
            ing = find_ingredient(name);
            if ing is None {
                picked = checked_fields(it.unit, it.price, it.allergens);
                ing = root ++> Ingredient(
                    name=name, unit=it.unit, price=it.price, allergens=picked
                );
            }
        }
        if ing is not None {
            uses = [edge made ->:UsesIngredient:-> ing];
            if len(uses) > 0 {
                uses[0].qty = uses[0].qty + it.quantity;
            } else {
                made +>:UsesIngredient(qty=it.quantity):+> ing;
            }
        }
    }
    return summary_of(made);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteResult {
    r = own_recipe(recipe_id);
    if allergen not in ALLERGENS {
        return SubstituteResult(ok=False, error="Pick one of the allergens Larder tracks.");
    }
    culprits: list[Culprit] = [];
    culprits_of(r, allergen, "", 1.0, culprits, []);
    if len(culprits) == 0 {
        return SubstituteResult(
            ok=True, allergen=allergen, error=f"{r.name} contains no {allergen}."
        );
    }
    named = [c.ingredient for c in culprits];
    others: list[str] = [];
    for ing in [r ->:UsesIngredient:->] {
        if ing.name not in named {
            others.append(ing.name);
        }
    }
    try {
        found = suggest_swaps(r.name, allergen, culprits, others);
        kept: list[SwapIdea] = [];
        for s in found {
            if s.substitute.strip() == "" {
                continue;
            }
            where = "";
            for c in culprits {
                if c.ingredient.lower() == s.ingredient.strip().lower() {
                    where = c.within;
                }
            }
            kept.append(
                SwapIdea(
                    ingredient=s.ingredient, within=where, substitute=s.substitute, reason=s.reason
                ),
            );
        }
        return SubstituteResult(ok=True, allergen=allergen, suggestions=kept);
    } except ByError as e {
        print("suggest_substitutes: the model failed:", e);
        return SubstituteResult(
            ok=False,
            allergen=allergen,
            error="The AI could not suggest substitutes right now. Please try again.",
        );
    }
}
