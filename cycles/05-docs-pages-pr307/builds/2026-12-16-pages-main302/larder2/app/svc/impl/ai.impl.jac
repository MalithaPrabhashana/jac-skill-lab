impl ai_trouble(e: ByError) -> str {
    said = str(e);
    if "key" in said.lower() and ("isn't set" in said or "not set" in said) {
        return "The AI service isn't set up on this server (no API key).";
    }
    if "timed out" in said.lower() or "timeout" in said.lower() {
        return "The AI service took too long to answer. Try again in a moment.";
    }
    return "The AI service couldn't answer just now. Try again in a moment.";
}

impl read_pasted_recipe(text: str) -> DraftReply {
    pasted = text.strip();
    if len(pasted) < 20 {
        return DraftReply(
            ok=False, error="Paste a whole recipe: its ingredients and its method.", draft=None
        );
    }
    if len(pasted) > 20000 {
        return DraftReply(
            ok=False, error="That text is too long. Paste one recipe at a time.", draft=None
        );
    }
    mine = [root --> [?:Ingredient]];
    known = [KnownIngredient(name=i.name, unit=i.unit) for i in mine];
    try {
        read = read_recipe(pasted, known);
    } except ByError as e {
        print("read_recipe failed:", e);
        return DraftReply(ok=False, error=ai_trouble(e), draft=None);
    }
    if len(read.items) == 0 {
        return DraftReply(
            ok=False,
            error="That doesn't look like a recipe. Paste a recipe with its ingredients and method.",
            draft=None,
        );
    }
    by_name: dict[str, Ingredient] = {};
    for i in mine {
        by_name[i.name.lower()] = i;
    }
    items: list[DraftItem] = [];
    for it in read.items {
        hit = by_name.get(it.existing.strip().lower(), by_name.get(it.name.strip().lower(), None));
        unit = it.unit.strip().lower() if it.unit.strip().lower() in UNITS else "g";
        qty = it.quantity if it.quantity > 0 else 1.0;
        if hit is not None {
            items.append(
                DraftItem(
                    name=hit.name,
                    qty=qty,
                    unit=hit.unit,
                    match_id=jid(hit),
                    price=hit.price,
                    allergens=[a for a in ALLERGENS if a in hit.allergens],
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=" ".join(it.name.split())[:80] or "Ingredient",
                    qty=qty,
                    unit=unit,
                    match_id="",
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
    draft = RecipeDraft(
        name=" ".join(read.name.split())[:80] or "Pasted recipe",
        servings=min(max(read.servings, 1), 1000),
        steps=[s.strip() for s in read.steps if s.strip() != ""],
        items=items,
    );
    return DraftReply(ok=True, error="", draft=draft);
}

impl save_draft(draft: RecipeDraft) -> str {
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="Keep at least one ingredient.");
    }
    name = clean_name(draft.name, "recipe");
    if draft.servings < 1 or draft.servings > 1000 {
        raise RemoteRejected(detail="A recipe makes between 1 and 1000 servings.");
    }
    for other in [root --> [?:Recipe]] {
        if other.name.lower() == name.lower() {
            raise RemoteRejected(
                detail=f"You already have a recipe called {other.name}. Rename this one."
            );
        }
    }
    needs: dict[str, float] = {};
    order: list[Ingredient] = [];
    for it in draft.items {
        if not (it.qty > 0) {
            raise RemoteRejected(
                detail=f"Give {it.name or 'every ingredient'} a quantity greater than 0."
            );
        }
        item: Ingredient | None = None;
        if it.match_id != "" {
            item = my_ingredient(it.match_id);
        } else {
            clean = clean_name(it.name, "ingredient");
            if it.unit not in UNITS {
                raise RemoteRejected(detail=f"{clean}: the unit must be g, ml or piece.");
            }
            if it.price < 0 {
                raise RemoteRejected(detail=f"{clean}: the price can't be negative.");
            }
            same = [i for i in [root --> [?:Ingredient]] if i.name.lower() == clean.lower()];
            if len(same) > 0 {
                item = same[0];
            } else {
                item = root ++> Ingredient(
                    name=clean,
                    unit=it.unit,
                    price=it.price,
                    allergens=[a for a in ALLERGENS if a in it.allergens],
                );
            }
        }
        if item is not None {
            key = jid(item);
            if key not in needs {
                order.append(item);
                needs[key] = 0.0;
            }
            needs[key] = needs[key] + it.qty;
        }
    }
    made = root ++> Recipe(
        name=name,
        servings=draft.servings,
        steps=[" ".join(s.split()) for s in draft.steps if s.strip() != ""],
    );
    for i in order {
        made +>:UsesIngredient(qty=needs[jid(i)]):+> i;
    }
    return jid(made);
}

impl suggest_substitutes(id: str, allergen: str) -> SubstituteReply {
    r = my_recipe(id);
    if allergen not in ALLERGENS {
        raise RemoteRejected(detail="Pick one of the six allergens.");
    }
    sources: list[str] = [];
    names: list[str] = [];
    for view in allergen_paths(r) {
        if view.allergen == allergen {
            for p in view.paths {
                where = "used directly" if p.via == "" else "inside " + " → ".join(p.chain);
                line = f"{p.ingredient} ({where})";
                if line not in sources {
                    sources.append(line);
                }
                if p.ingredient not in names {
                    names.append(p.ingredient);
                }
            }
        }
    }
    if len(sources) == 0 {
        return SubstituteReply(ok=True, error="", allergen=allergen, items=[]);
    }
    try {
        ideas = suggest(r.name, allergen, sources);
    } except ByError as e {
        print("suggest failed:", e);
        return SubstituteReply(ok=False, error=ai_trouble(e), allergen=allergen, items=[]);
    }
    items = [
        Substitute(
            ingredient=i.ingredient.strip(),
            replacement=i.replacement.strip(),
            reason=i.reason.strip(),
        )
        for i in ideas
        if i.replacement.strip() != ""
    ];
    if len(items) == 0 {
        return SubstituteReply(
            ok=False,
            error="The AI didn't suggest anything this time. Try again.",
            allergen=allergen,
            items=[],
        );
    }
    return SubstituteReply(ok=True, error="", allergen=allergen, items=items);
}
