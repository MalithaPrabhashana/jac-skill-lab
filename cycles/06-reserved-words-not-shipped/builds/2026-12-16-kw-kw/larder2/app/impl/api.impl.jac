impl my_ingredients -> list[Ingredient] {
    return sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
}

impl my_ingredient(id: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl whoami -> str {
    return caller();
}

impl list_ingredients -> list[IngredientInfo] {
    return [
        ingredient_info(i, sorted([r.name for r in [i <-:UsesIngredient:<-]]))
        for i in my_ingredients()
    ];
}

impl save_ingredient(id: str, name: str, unit: str, price: float, allergens: list[str]) -> Outcome {
    problem = ingredient_problem(name, unit, price, allergens);
    if problem != "" {
        return Outcome(ok=False, message=problem);
    }
    with writing {
        for other in [root --> [?:Ingredient]] {
            if same_name(other.name, name) and jid(other) != id {
                return Outcome(
                    ok=False, message=f"You already have an ingredient called {other.name}."
                );
            }
        }
        if id == "" {
            made = root ++> Ingredient(
                name=tidy(name), unit=unit, price=price, allergens=sorted_allergens(allergens)
            );
            return Outcome(ok=True, message=f"Added {made.name}.", id=jid(made));
        }
        found = my_ingredient(id);
        if found is None {
            return Outcome(ok=False, message="That ingredient is not in your larder.");
        }
        found.name = tidy(name);
        found.unit = unit;
        found.price = price;
        found.allergens = sorted_allergens(allergens);
        return Outcome(ok=True, message=f"Saved {found.name}.", id=id);
    }
}

impl delete_ingredient(id: str) -> Outcome {
    found = my_ingredient(id);
    if found is None {
        return Outcome(ok=False, message="That ingredient is not in your larder.");
    }
    users = sorted([r.name for r in [found <-:UsesIngredient:<-]]);
    if len(users) > 0 {
        return Outcome(
            ok=False,
            message=f"{found.name} is used in {', '.join(users)}. Take it out of those recipes "
                f"first.",
        );
    }
    name = found.name;
    remove(found);
    return Outcome(ok=True, message=f"Removed {name}.");
}

impl my_recipes -> list[Recipe] {
    return sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
}

impl my_recipe(id: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl name_taken(name: str, id: str) -> str {
    for other in [root --> [?:Recipe]] {
        if same_name(other.name, name) and jid(other) != id {
            return f"You already have a recipe called {other.name}.";
        }
    }
    return "";
}

impl list_recipes -> list[RecipeCard] {
    return [recipe_card(r) for r in my_recipes()];
}

impl get_recipe(id: str) -> RecipeDetail | None {
    found = my_recipe(id);
    if found is None {
        return None;
    }
    return recipe_detail(found);
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> Outcome {
    kept = clean_steps(steps);
    problem = recipe_problem(name, servings, kept);
    if problem != "" {
        return Outcome(ok=False, message=problem);
    }
    with writing {
        taken = name_taken(name, "");
        if taken != "" {
            return Outcome(ok=False, message=taken);
        }
        made = root ++> Recipe(name=tidy(name), servings=servings, steps=kept);
        return Outcome(ok=True, message=f"Created {made.name}.", id=jid(made));
    }
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    kept = clean_steps(steps);
    problem = recipe_problem(name, servings, kept);
    if problem != "" {
        return Outcome(ok=False, message=problem);
    }
    with writing {
        found = my_recipe(id);
        if found is None {
            return Outcome(ok=False, message="That recipe is not one of yours.");
        }
        taken = name_taken(name, id);
        if taken != "" {
            return Outcome(ok=False, message=taken);
        }
        found.name = tidy(name);
        found.servings = servings;
        found.steps = kept;
        return Outcome(ok=True, message=f"Saved {found.name}.", id=id);
    }
}

impl delete_recipe(id: str) -> Outcome {
    with writing {
        found = my_recipe(id);
        if found is None {
            return Outcome(ok=False, message="That recipe is not one of yours.");
        }
        users = sorted([p.name for p in [found <-:UsesRecipe:<-]]);
        if len(users) > 0 {
            return Outcome(
                ok=False,
                message=f"{found.name} is used in {', '.join(users)}. Take it out of those recipes "
                    f"first.",
            );
        }
        name = found.name;
        planned = len([found <-:Planned:<-]);
        remove(found);
        if planned > 0 {
            return Outcome(ok=True, message=f"Deleted {name} and took it off your week plan.");
        }
        return Outcome(ok=True, message=f"Deleted {name}.");
    }
}

impl add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome {
    if qty <= 0 or qty > 1000000 {
        return Outcome(ok=False, message="Enter a quantity greater than 0.");
    }
    with writing {
        r = my_recipe(recipe_id);
        if r is None {
            return Outcome(ok=False, message="That recipe is not one of yours.");
        }
        if kind == "ingredient" {
            i = my_ingredient(target_id);
            if i is None {
                return Outcome(ok=False, message="Pick an ingredient from your larder.");
            }
            same = [edge r ->:UsesIngredient:-> i];
            if len(same) > 0 {
                same[0].qty = qty;
                return Outcome(ok=True, message=f"{i.name} is now {amount(qty)} {i.unit}.");
            }
            r +>:UsesIngredient(qty=qty):+> i;
            return Outcome(ok=True, message=f"Added {amount(qty)} {i.unit} of {i.name}.");
        }
        if kind == "recipe" {
            s = my_recipe(target_id);
            if s is None {
                return Outcome(ok=False, message="Pick one of your recipes.");
            }
            loop = loop_path(r, s);
            if len(loop) > 0 {
                return Outcome(
                    ok=False,
                    message=f"{r.name} can't use {s.name}: that would make a loop, "
                        f"{' → '.join(loop)}. A recipe can't contain itself.",
                );
            }
            again = [edge r ->:UsesRecipe:-> s];
            if len(again) > 0 {
                again[0].servings = qty;
                return Outcome(ok=True, message=f"{s.name} is now {amount(qty)} servings.");
            }
            r +>:UsesRecipe(servings=qty):+> s;
            return Outcome(ok=True, message=f"Added {amount(qty)} servings of {s.name}.");
        }
        return Outcome(ok=False, message="A recipe uses an ingredient or another recipe.");
    }
}

impl change_use(recipe_id: str, use_id: str, qty: float) -> Outcome {
    if qty <= 0 or qty > 1000000 {
        return Outcome(ok=False, message="Enter a quantity greater than 0.");
    }
    with writing {
        r = my_recipe(recipe_id);
        if r is None {
            return Outcome(ok=False, message="That recipe is not one of yours.");
        }
        for e in ingredient_uses(r) {
            if jid(e) == use_id {
                e.qty = qty;
                return Outcome(ok=True, message="Quantity saved.");
            }
        }
        for u in recipe_uses(r) {
            if jid(u) == use_id {
                u.servings = qty;
                return Outcome(ok=True, message="Servings saved.");
            }
        }
        return Outcome(ok=False, message="That item is no longer in the recipe.");
    }
}

impl remove_use(recipe_id: str, use_id: str) -> Outcome {
    with writing {
        r = my_recipe(recipe_id);
        if r is None {
            return Outcome(ok=False, message="That recipe is not one of yours.");
        }
        for e in ingredient_uses(r) {
            if jid(e) == use_id {
                i = ingredient_of(e);
                r del ->:UsesIngredient:-> i;
                return Outcome(ok=True, message=f"Took out {i.name}.");
            }
        }
        for u in recipe_uses(r) {
            if jid(u) == use_id {
                s = recipe_of(u);
                r del ->:UsesRecipe:-> s;
                return Outcome(ok=True, message=f"Took out {s.name}.");
            }
        }
        return Outcome(ok=False, message="That item is no longer in the recipe.");
    }
}

impl parse_recipe(text: str) -> DraftResult {
    if len(text.strip()) < 20 {
        return DraftResult(
            ok=False, error="Paste a whole recipe: its ingredients with quantities, and its method."
        );
    }
    if len(text) > 20000 {
        return DraftResult(
            ok=False, error="That's too long for one recipe. Paste one recipe at a time."
        );
    }
    larder = list_ingredients();
    recipes = list_recipes();
    known = [KnownIngredient(name=i.name, unit=i.unit) for i in larder];
    try {
        read = read_recipe(text, known, [c.name for c in recipes]);
        if len(read.items) == 0 {
            return DraftResult(
                ok=False,
                error="The AI found no ingredients in that text. Check it's a recipe, then try "
                    "again.",
            );
        }
        return DraftResult(ok=True, draft=to_draft(read, larder, recipes));
    } except ByError as err {
        print("parse_recipe: the model failed:", err);
        return DraftResult(ok=False, error=ai_trouble(str(err), "read the recipe"));
    } except Exception as err {
        print("parse_recipe: failed:", type(err).__name__, err);
        return DraftResult(
            ok=False, error="Something went wrong while the AI read the recipe. Try again."
        );
    }
}

impl save_draft(draft: Draft) -> Outcome {
    kept = clean_steps(draft.steps);
    problem = recipe_problem(draft.name, draft.servings, kept);
    if problem != "" {
        return Outcome(ok=False, message=problem);
    }
    if len(draft.items) == 0 {
        return Outcome(ok=False, message="Keep at least one ingredient.");
    }
    for item in draft.items {
        if item.quantity <= 0 or item.quantity > 1000000 {
            return Outcome(ok=False, message=f"Give {item.name} a quantity greater than 0.");
        }
        if item.kind == "new" {
            bad = ingredient_problem(item.name, item.unit, item.price, item.allergens);
            if bad != "" {
                return Outcome(ok=False, message=f"{item.name}: {bad}");
            }
        } elif item.kind != "ingredient" and item.kind != "recipe" {
            return Outcome(ok=False, message=f"{item.name} is neither an ingredient nor a recipe.");
        }
    }
    with writing {
        taken = name_taken(draft.name, "");
        if taken != "" {
            return Outcome(ok=False, message=taken + " Change the name, then save.");
        }
        for item in draft.items {
            if item.kind == "ingredient" and my_ingredient(item.ref_id) is None {
                return Outcome(ok=False, message=f"{item.name} is no longer in your larder.");
            }
            if item.kind == "recipe" and my_recipe(item.ref_id) is None {
                return Outcome(ok=False, message=f"{item.name} is no longer one of your recipes.");
            }
        }
        r = root ++> Recipe(name=tidy(draft.name), servings=draft.servings, steps=kept);
        added = 0;
        for item in draft.items {
            if item.kind == "recipe" {
                s = my_recipe(item.ref_id);
                if s is not None {
                    again = [edge r ->:UsesRecipe:-> s];
                    if len(again) > 0 {
                        again[0].servings += item.quantity;
                    } else {
                        r +>:UsesRecipe(servings=item.quantity):+> s;
                    }
                }
                continue;
            }
            i: Ingredient | None = None;
            if item.kind == "ingredient" {
                i = my_ingredient(item.ref_id);
            } else {
                for other in [root --> [?:Ingredient]] {
                    if same_name(other.name, item.name) {
                        i = other;
                    }
                }
                if i is None {
                    i = root ++> Ingredient(
                        name=tidy(item.name),
                        unit=item.unit,
                        price=item.price,
                        allergens=sorted_allergens(item.allergens),
                    );
                    added += 1;
                }
            }
            if i is not None {
                same = [edge r ->:UsesIngredient:-> i];
                if len(same) > 0 {
                    same[0].qty += item.quantity;
                } else {
                    r +>:UsesIngredient(qty=item.quantity):+> i;
                }
            }
        }
        extra = f" and added {added} new ingredient{'' if added == 1 else 's'} to your larder"
            if added > 0
            else "";
        return Outcome(ok=True, message=f"Saved {r.name}{extra}.", id=jid(r));
    }
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SwapResult {
    r = my_recipe(recipe_id);
    if r is None {
        return SwapResult(ok=False, error="That recipe is not one of yours.");
    }
    if allergen not in ALLERGENS {
        return SwapResult(ok=False, error=f"Pick one of: {', '.join(ALLERGENS)}.");
    }
    culprits = culprits_of(allergen_paths(r, allergen, {}), r.name);
    if len(culprits) == 0 {
        return SwapResult(
            ok=False, error=f"{r.name} has no {allergen} in it, so there's nothing to swap."
        );
    }
    named = [
        c.ingredient + ("" if c.in_recipe == r.name else f" (in {c.in_recipe})")
        for c in culprits
    ];
    try {
        swaps = suggest_swaps(r.name, allergen, culprits);
        if len(swaps) == 0 {
            return SwapResult(
                ok=False, error="The AI had no suggestions this time. Try again.", culprits=named
            );
        }
        return SwapResult(ok=True, culprits=named, swaps=swaps);
    } except ByError as err {
        print("suggest_substitutes: the model failed:", err);
        return SwapResult(
            ok=False, error=ai_trouble(str(err), "suggest substitutes"), culprits=named
        );
    } except Exception as err {
        print("suggest_substitutes: failed:", type(err).__name__, err);
        return SwapResult(
            ok=False, error="Something went wrong while asking the AI. Try again.", culprits=named
        );
    }
}

impl ai_trouble(detail: str, doing: str) -> str {
    said = detail.lower();
    if "api_key" in said or "401" in said or "isn't set" in said {
        return f"The AI couldn't {doing}: the server's AI key is missing or not accepted.";
    }
    if "429" in said or "rate" in said {
        return f"The AI is busy right now and couldn't {doing}. Wait a moment, then try again.";
    }
    if "timed out" in said or "timeout" in said {
        return f"The AI took too long to {doing}. Try again.";
    }
    if "doesn't fit" in said {
        return f"The AI's answer came back garbled, so it couldn't {doing}. Try again.";
    }
    return f"The AI couldn't {doing} just now. Try again in a moment.";
}

impl my_week -> Week {
    found = [root --> [?:Week]];
    if len(found) > 0 {
        return found[0];
    }
    return root ++> Week();
}

impl my_plans -> list[Planned] {
    found = [root --> [?:Week]];
    if len(found) == 0 {
        return [];
    }
    return [edge found[0] ->:Planned:->];
}

impl get_plan -> list[PlanEntry] {
    entries = [plan_entry(e) for e in my_plans()];
    return sorted(entries, key=lambda (p: PlanEntry) -> str { str(p.day) + p.recipe_name.lower() });
}

impl plan_recipe(recipe_id: str, day: int, servings: float) -> Outcome {
    if day < 0 or day > 6 {
        return Outcome(ok=False, message="Pick a day of the week.");
    }
    if servings <= 0 or servings > 10000 {
        return Outcome(ok=False, message="Enter a number of servings greater than 0.");
    }
    with writing {
        r = my_recipe(recipe_id);
        if r is None {
            return Outcome(ok=False, message="Pick one of your recipes.");
        }
        week = my_week();
        for e in [edge week ->:Planned:-> r] {
            if e.day == day {
                e.servings += servings;
                return Outcome(
                    ok=True,
                    message=f"{r.name} on {DAYS[day]} is now {amount(e.servings)} servings.",
                );
            }
        }
        week +>:Planned(day=day, servings=servings):+> r;
        return Outcome(
            ok=True, message=f"Planned {amount(servings)} servings of {r.name} on {DAYS[day]}."
        );
    }
}

impl change_planned(entry_id: str, servings: float) -> Outcome {
    if servings <= 0 or servings > 10000 {
        return Outcome(ok=False, message="Enter a number of servings greater than 0.");
    }
    with writing {
        for e in my_plans() {
            if jid(e) == entry_id {
                e.servings = servings;
                return Outcome(ok=True, message="Servings saved.");
            }
        }
        return Outcome(ok=False, message="That meal is no longer on your plan.");
    }
}

impl unplan(entry_id: str) -> Outcome {
    with writing {
        for e in my_plans() {
            if jid(e) == entry_id {
                name = planned_of(e).name;
                day = DAYS[e.day];
                del e;
                return Outcome(ok=True, message=f"Took {name} off {day}.");
            }
        }
        return Outcome(ok=False, message="That meal is no longer on your plan.");
    }
}

impl clear_plan -> Outcome {
    with writing {
        plans = my_plans();
        for e in plans {
            del e;
        }
        return Outcome(ok=True, message="Cleared the week.");
    }
}

impl shopping_list -> ShoppingList {
    return shop(my_plans());
}
