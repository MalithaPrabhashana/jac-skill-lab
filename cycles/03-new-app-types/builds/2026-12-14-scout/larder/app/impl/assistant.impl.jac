impl short_reason(err: Exception) -> str {
    said = " ".join(str(err).split());
    if said == "" {
        said = type(err).__name__;
    }
    return said[:180] + ("…" if len(said) > 180 else "");
}

impl read_pasted(text: str) -> DraftReply {
    pasted = text.strip();
    if pasted == "" {
        return DraftReply(ok=False, error="Paste a recipe first.");
    }
    if len(pasted) > MAX_PASTE {
        return DraftReply(
            ok=False, error=f"That is too long: paste at most {MAX_PASTE} characters."
        );
    }
    larder = [LarderEntry(name=ing.name, unit=ing.unit) for ing in [root --> [?:Ingredient]]];
    try {
        got = read_recipe(pasted, larder);
    } except ByError as err {
        return DraftReply(ok=False, error=f"The AI couldn't read this recipe: {short_reason(err)}");
    } except Exception as err {
        return DraftReply(
            ok=False, error=f"Something went wrong reading the recipe: {short_reason(err)}"
        );
    }
    items: list[DraftItem] = [];
    for it in got.items {
        known = ingredient_named(it.larder_match) if it.larder_match.strip() != "" else None;
        if known is None {
            known = ingredient_named(it.name);
        }
        if known is not None {
            items.append(
                DraftItem(
                    name=known.name,
                    qty=max(it.quantity, 0.0),
                    unit=known.unit,
                    match_id=jid(known),
                    price=known.price,
                    allergens=known.allergens,
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=clean_name(it.name),
                    qty=max(it.quantity, 0.0),
                    unit=it.unit if it.unit in UNITS else "g",
                    match_id="",
                    price=round(max(it.typical_price, 0.0), 5),
                    allergens=clean_allergens(it.allergens),
                ),
            );
        }
    }
    title = clean_name(got.name);
    return DraftReply(
        ok=True,
        draft=DraftRecipe(
            name=title if title != "" else "Untitled recipe",
            servings=max(got.servings, 1),
            steps=[s.strip() for s in got.steps if s.strip() != ""],
            items=items,
        ),
    );
}

impl save_draft(draft: DraftRecipe) -> Outcome {
    title = clean_name(draft.name);
    if title == "" {
        return Outcome(ok=False, message="Give the recipe a name.");
    }
    if draft.servings < 1 {
        return Outcome(ok=False, message="A recipe makes at least 1 serving.");
    }
    same = recipe_named(title);
    if same is not None {
        return Outcome(
            ok=False, message=f"You already have a recipe called {same.name}: pick another name."
        );
    }
    if len(draft.items) == 0 {
        return Outcome(
            ok=False, message="The recipe uses nothing yet: add at least one ingredient."
        );
    }
    found: list[Ingredient | None] = [];
    for it in draft.items {
        label = clean_name(it.name);
        if label == "" {
            return Outcome(ok=False, message="Every ingredient needs a name.");
        }
        if it.qty <= 0 {
            return Outcome(ok=False, message=f"Give {label} a quantity above zero.");
        }
        if it.match_id != "" {
            ing = find_ingredient(it.match_id);
            if ing is None {
                return Outcome(ok=False, message=f"{label} is no longer in your larder.");
            }
            found.append(ing);
        } else {
            if it.unit not in UNITS {
                return Outcome(ok=False, message=f"{label}'s unit must be g, ml or piece.");
            }
            if it.price < 0 {
                return Outcome(ok=False, message=f"{label}'s price can't be negative.");
            }
            found.append(ingredient_named(label));
        }
    }
    made: dict[str, Ingredient] = {};
    amounts: dict[str, float] = {};
    order: list[str] = [];
    added: list[str] = [];
    for (n, it) in enumerate(draft.items) {
        ing = found[n];
        if ing is None {
            label = clean_name(it.name);
            key = label.lower();
            if key in made {
                ing = made[key];
            } else {
                ing = root ++> Ingredient(
                    name=label,
                    unit=it.unit,
                    price=it.price,
                    allergens=clean_allergens(it.allergens),
                );
                made[key] = ing;
                added.append(label);
            }
        }
        key = jid(ing);
        if key not in amounts {
            order.append(key);
            amounts[key] = 0.0;
        }
        amounts[key] = amounts[key] + it.qty;
    }
    r = root ++> Recipe(
        name=title,
        servings=draft.servings,
        steps=[s.strip() for s in draft.steps if s.strip() != ""],
    );
    for key in order {
        ing = find_ingredient(key);
        if ing is not None {
            r +>:UsesIngredient(qty=amounts[key]):+> ing;
        }
    }
    note = f" and added {len(added)} new ingredient{'' if len(added) == 1 else 's'} to your larder"
        if len(added) > 0
        else "";
    return Outcome(ok=True, message=f"Saved {title}{note}.", id=jid(r));
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteReply {
    r = find_recipe(recipe_id);
    if r is None {
        return SubstituteReply(ok=False, error="That recipe is not in your collection.");
    }
    if allergen not in ALLERGENS {
        return SubstituteReply(ok=False, error="Pick one of the listed allergens.");
    }
    sources = [s for s in allergen_sources(r) if s.allergen == allergen];
    bringing: list[str] = [];
    for s in sources {
        where = f" (in {s.path[-1]})" if len(s.path) > 0 else "";
        line = s.ingredient + where;
        if line not in bringing {
            bringing.append(line);
        }
    }
    if len(bringing) == 0 {
        return SubstituteReply(ok=True, allergen=allergen, sources=[], suggestions=[]);
    }
    amounts: dict[str, float] = {};
    seen: dict[str, Ingredient] = {};
    add_amounts(r, 1.0, amounts, seen);
    others = sorted([ing.name for ing in seen.values() if allergen not in ing.allergens]);
    try {
        ideas = find_substitutes(r.name, allergen, bringing, others);
    } except ByError as err {
        return SubstituteReply(
            ok=False,
            allergen=allergen,
            sources=bringing,
            error=f"The AI couldn't suggest substitutes: {short_reason(err)}",
        );
    } except Exception as err {
        return SubstituteReply(
            ok=False,
            allergen=allergen,
            sources=bringing,
            error=f"Something went wrong asking for substitutes: {short_reason(err)}",
        );
    }
    return SubstituteReply(
        ok=True,
        allergen=allergen,
        sources=bringing,
        suggestions=[
            Substitute(replaces=i.replaces, suggestion=i.suggestion, reason=i.reason)
            for i in ideas
            if i.suggestion.strip() != ""
        ],
    );
}
