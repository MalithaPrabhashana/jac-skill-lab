impl ai_failure(e: ByError) -> RemoteRejected {
    reason = str(e);
    if "OPENAI_API_KEY" in reason or "401" in reason {
        return RemoteRejected(
            detail="The AI service isn't set up on this server (no valid API key)."
        );
    }
    if "timed out" in reason.lower() or "timeout" in reason.lower() {
        return RemoteRejected(detail="The AI took too long to answer. Try again.");
    }
    return RemoteRejected(detail="The AI couldn't answer just now. Try again in a moment.");
}

impl name_key(name: str) -> str {
    base = name.split("(")[0] if "(" in name else name;
    k = " ".join(base.lower().replace("-", " ").split());
    if k.endswith("es")
        and len(k) > 4
        and (k.endswith("oes") or k.endswith("ches") or k.endswith("shes"))
    {
        return k[:-2];
    }
    if k.endswith("s") and not k.endswith("ss") and len(k) > 3 {
        return k[:-1];
    }
    return k;
}

impl draft_from_text(text: str) -> RecipeDraft {
    t = text.strip();
    if len(t) < 20 {
        raise RemoteRejected(detail="Paste the whole recipe: its ingredients and its method.");
    }
    if len(t) > 20000 {
        raise RemoteRejected(detail="That's too long for one recipe: 20,000 characters at most.");
    }
    larder = ingredients();
    mine = recipes();
    read: ReadRecipe | None = None;
    try {
        read = read_recipe(
            t,
            [Known(name=i.name, unit=i.unit) for i in larder],
            [Known(name=r.name, unit=f"makes {r.servings} servings") for r in mine],
        );
    } except ByError as e {
        print("draft_from_text: AI failed:", e);
        raise ai_failure(e);
    }
    if read is None {
        raise RemoteRejected(detail="The AI couldn't answer just now. Try again in a moment.");
    }
    by_name: dict[str, Ingredient] = {};
    for i in larder {
        by_name[name_key(i.name)] = i;
    }
    rec_by_name: dict[str, Recipe] = {};
    for r in mine {
        rec_by_name[name_key(r.name)] = r;
    }
    items: list[DraftItem] = [];
    for it in read.items {
        key = name_key(it.name);
        unit = it.unit.name.lower();
        if it.quantity <= 0.0 {
            continue;
        }
        if key in rec_by_name {
            r = rec_by_name[key];
            items.append(
                DraftItem(
                    kind="recipe", name=r.name, qty=it.quantity, unit="servings", match_id=jid(r)
                ),
            );
        } elif key in by_name {
            i = by_name[key];
            items.append(
                DraftItem(
                    kind="ingredient",
                    name=i.name,
                    qty=it.quantity,
                    unit=i.unit,
                    match_id=jid(i),
                    price=i.price,
                    allergens=ordered_allergens(i.allergens),
                ),
            );
        } else {
            items.append(
                DraftItem(
                    kind="ingredient",
                    name=" ".join(it.name.split()),
                    qty=it.quantity,
                    unit=unit,
                    price=round(
                        max(it.typical_price, 0.0) / (1.0 if unit == "piece" else 1000.0), 6
                    ),
                    allergens=ordered_allergens([a.lower() for a in it.allergens]),
                ),
            );
        }
    }
    return RecipeDraft(
        name=" ".join(read.name.split()) or "Imported recipe",
        servings=max(1, min(read.servings, 1000)),
        steps=clean_steps(read.steps),
        items=items,
    );
}

impl save_draft(draft: RecipeDraft) -> str {
    n = check_recipe(draft.name, draft.servings, "");
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="The recipe uses nothing yet: keep at least one ingredient.");
    }
    r = root ++> Recipe(name=n, servings=draft.servings, steps=clean_steps(draft.steps));
    for it in draft.items {
        q = check_qty(it.qty);
        if it.kind == "recipe" {
            s = find_recipe(it.match_id);
            if len([edge r ->:UsesRecipe:-> s]) > 0 {
                for link in [edge r ->:UsesRecipe:-> s] {
                    link.qty += q;
                }
            } else {
                r +>:UsesRecipe(qty=q):+> s;
            }
            continue;
        }
        i: Ingredient | None = None;
        if it.match_id != "" {
            i = find_ingredient(it.match_id);
        } else {
            i = ingredient_named(it.name);
            if i is None {
                nm = check_ingredient(it.name, it.unit, it.price, it.allergens, "");
                i = root ++> Ingredient(
                    name=nm, unit=it.unit, price=it.price, allergens=ordered_allergens(it.allergens)
                );
            }
        }
        if i is not None {
            if len([edge r ->:UsesIngredient:-> i]) > 0 {
                for e in [edge r ->:UsesIngredient:-> i] {
                    e.qty += q;
                }
            } else {
                r +>:UsesIngredient(qty=q):+> i;
            }
        }
    }
    return jid(r);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> list[Substitute] {
    r = find_recipe(recipe_id);
    if allergen not in ALLERGENS {
        raise RemoteRejected(detail="Pick one of the six allergens.");
    }
    into: dict[str, list[list[str]]] = {};
    allergen_paths(r, [], set(), into);
    paths = into.get(allergen, []);
    if len(paths) == 0 {
        raise RemoteRejected(detail=f"{r.name} has no {allergen} in it.");
    }
    where: dict[str, str] = {};
    for p in paths {
        ing = p[-1];
        place = r.name if len(p) == 1 else p[-2];
        if ing not in where {
            where[ing] = place;
        }
    }
    listed = [f"{ing} (in {place})" for (ing, place) in where.items()];
    swaps: list[Swap] = [];
    try {
        swaps = suggest_swaps(r.name, allergen, listed, r.steps);
    } except ByError as e {
        print("suggest_substitutes: AI failed:", e);
        raise ai_failure(e);
    }
    out: list[Substitute] = [];
    for s in swaps {
        base = s.ingredient.split(" (in ")[0].strip();
        out.append(
            Substitute(
                ingredient=base, substitute=s.substitute, reason=s.reason, via=where.get(base, "")
            ),
        );
    }
    return out;
}
