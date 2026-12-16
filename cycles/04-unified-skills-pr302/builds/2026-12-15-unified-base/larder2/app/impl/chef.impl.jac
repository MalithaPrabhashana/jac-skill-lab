impl describe_larder -> list[str] {
    return [f"{i.name} ({i.unit})" for i in my_ingredients()];
}

impl ai_failure(what: str, err: Exception) -> str {
    text = str(err);
    reason = "the AI service did not answer";
    if "timed out" in text or "timeout" in text.lower() {
        reason = "the AI service took too long to answer";
    } elif "429" in text {
        reason = "the AI service is busy right now";
    } elif "401" in text or "API_KEY" in text {
        reason = "the AI service is not set up on this server";
    } elif "doesn't fit" in text or "decode" in text.lower() {
        reason = "the AI gave an answer Larder could not use";
    }
    return f"Couldn't {what}: {reason}. Please try again.";
}

impl to_draft(read: ReadRecipe) -> DraftRecipe {
    items: list[DraftItem] = [];
    places: dict[str, int] = {};
    for it in read.items {
        name = " ".join(it.name.split());
        if name == "" {
            continue;
        }
        quantity = it.quantity if it.quantity > 0.0 else 0.0;
        made: DraftItem | None = None;
        if it.kind == "recipe" {
            r = recipe_named(it.matches);
            if r is None {
                r = recipe_named(name);
            }
            if r is not None {
                made = DraftItem(
                    kind="recipe",
                    name=r.name,
                    existing_id=jid(r),
                    quantity=quantity,
                    unit="servings",
                    price=0.0,
                    allergens=[],
                    note="One of your recipes",
                );
            }
        }
        if made is None {
            found = ingredient_named(it.matches) if it.matches != "" else None;
            if found is None {
                found = ingredient_named(name);
            }
            if found is not None {
                note = "In your larder";
                if it.unit != found.unit {
                    note = f"AI gave {it.unit}: check the quantity is in {found.unit}";
                }
                made = DraftItem(
                    kind="ingredient",
                    name=found.name,
                    existing_id=jid(found),
                    quantity=quantity,
                    unit=found.unit,
                    price=found.price,
                    allergens=found.allergens,
                    note=note,
                );
            } else {
                made = DraftItem(
                    kind="ingredient",
                    name=name[:80],
                    existing_id="",
                    quantity=quantity,
                    unit=it.unit if it.unit in UNITS else "piece",
                    price=round(it.price, 4) if it.price > 0.0 else 0.0,
                    allergens=[a for a in ALLERGENS if a in it.allergens],
                    note="New ingredient",
                );
            }
        }
        if made is None {
            continue;
        }
        key = made.kind + ":" + (made.existing_id or made.name.lower());
        if key in places {
            items[places[key]].quantity = items[places[key]].quantity + made.quantity;
        } else {
            places[key] = len(items);
            items.append(made);
        }
    }
    servings = read.servings if read.servings >= 1 and read.servings <= 1000 else 4;
    return DraftRecipe(
        name=" ".join(read.name.split())[:80] or "Imported recipe",
        servings=servings,
        steps=clean_steps(read.steps),
        items=items,
    );
}

impl draft_recipe(text: str) -> DraftRecipe {
    body = text.strip();
    if len(body) < 20 {
        raise RemoteRejected(detail="Paste a whole recipe first: what it uses and how to make it.");
    }
    if len(body) > 20000 {
        raise RemoteRejected(detail="That text is too long. Paste one recipe at a time.");
    }
    read: ReadRecipe | None = None;
    try {
        read = read_recipe(body, describe_larder(), [r.name for r in my_recipes()]);
    } except Exception as e {
        print("draft_recipe: AI call failed:", e);
        raise RemoteRejected(detail=ai_failure("read that recipe", e));
    }
    if read is None or len(read.items) == 0 {
        raise RemoteRejected(
            detail="The AI found no ingredients in that text. Check it is a recipe and try again."
        );
    }
    return to_draft(read);
}

impl save_draft(draft: DraftRecipe) -> RecipeSummary {
    text = clean_name(draft.name);
    if recipe_named(text) is not None {
        raise RemoteRejected(
            detail=f"You already have a recipe called '{text}'. Rename this one to save it."
        );
    }
    servings = check_servings(draft.servings);
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="The recipe uses nothing. Add at least one ingredient.");
    }
    for it in draft.items {
        if it.quantity <= 0.0 or it.quantity > 1000000.0 {
            raise RemoteRejected(detail=f"Give '{it.name}' a quantity more than zero.");
        }
        if it.kind == "recipe" {
            find_recipe(it.existing_id);
        } elif it.existing_id != "" {
            find_ingredient(it.existing_id);
        } else {
            clean_name(it.name);
            check_ingredient(it.unit, it.price, it.allergens);
        }
    }
    r = root ++> Recipe(name=text, servings=servings, steps=clean_steps(draft.steps));
    for it in draft.items {
        if it.kind == "recipe" {
            sub = find_recipe(it.existing_id);
            links = [edge r ->:UsesRecipe:-> sub];
            if len(links) > 0 {
                links[0].servings = links[0].servings + it.quantity;
            } else {
                r +>:UsesRecipe(servings=it.quantity):+> sub;
            }
            continue;
        }
        i: Ingredient | None = None;
        if it.existing_id != "" {
            i = find_ingredient(it.existing_id);
        } else {
            i = ingredient_named(clean_name(it.name));
            if i is None {
                i = root ++> Ingredient(
                    name=clean_name(it.name),
                    unit=it.unit,
                    price=it.price,
                    allergens=check_ingredient(it.unit, it.price, it.allergens),
                );
            }
        }
        if i is not None {
            kept = [edge r ->:UsesIngredient:-> i];
            if len(kept) > 0 {
                kept[0].quantity = kept[0].quantity + it.quantity;
            } else {
                r +>:UsesIngredient(quantity=it.quantity):+> i;
            }
        }
    }
    return summary(r);
}

impl suggest_substitutes(id: str, allergen: str) -> list[Suggestion] {
    if allergen not in ALLERGENS {
        raise RemoteRejected(detail="Pick one of the allergens Larder knows.");
    }
    r = find_recipe(id);
    chains = allergen_chains(r, {});
    if allergen not in chains {
        raise RemoteRejected(detail=f"{r.name} contains no {allergen}.");
    }
    places: dict[str, list[str]] = {};
    order: list[str] = [];
    for c in chains[allergen] {
        ing = c[-1];
        where = c[-2] if len(c) > 1 else r.name;
        if ing not in places {
            places[ing] = [];
            order.append(ing);
        }
        if where not in places[ing] {
            places[ing].append(where);
        }
    }
    culprits = [f"{ing} (in {', '.join(places[ing])})" for ing in order];
    uses = [i.name for i in [r ->:UsesIngredient:->]] + [s.name for s in [r ->:UsesRecipe:->]];
    dish = f"{r.name}, which uses " + ", ".join(uses);
    swaps: list[Swap] = [];
    try {
        swaps = suggest_swaps(dish, allergen, culprits, describe_larder());
    } except Exception as e {
        print("suggest_substitutes: AI call failed:", e);
        raise RemoteRejected(detail=ai_failure("get substitutes", e));
    }
    found: list[Suggestion] = [];
    for s in swaps {
        name = s.ingredient.split(" (in ")[0].strip();
        where = ", ".join(places[name]) if name in places else "";
        if s.substitute.strip() == "" {
            continue;
        }
        found.append(
            Suggestion(
                ingredient=name,
                found_in=where,
                substitute=s.substitute.strip(),
                reason=s.reason.strip(),
            ),
        );
    }
    if len(found) == 0 {
        raise RemoteRejected(detail="The AI gave no usable suggestions. Please try again.");
    }
    return found;
}
