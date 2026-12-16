impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl check_recipe(id: str, name: str, servings: int) -> str {
    if name.strip() == "" {
        return "Give the recipe a name.";
    }
    if servings < 1 {
        return "A recipe makes at least 1 serving.";
    }
    same = recipe_named(name);
    if same is not None and jid(same) != id {
        return f"There is already a recipe called {same.name}.";
    }
    return "";
}

impl summary(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r),
        allergens=allergens_of(r),
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
    );
}

impl uses_of(r: Recipe) -> list[UseView] {
    out: list[UseView] = [];
    for i in [r ->:UsesIngredient:->] {
        for e in [edge r ->:UsesIngredient:-> i] {
            out.append(
                UseView(
                    kind="ingredient",
                    id=jid(i),
                    name=i.name,
                    qty=e.qty,
                    unit=i.unit,
                    cost=e.qty * i.price,
                    allergens=[a for a in ALLERGENS if a in i.allergens],
                ),
            );
        }
    }
    for s in [r ->:UsesRecipe:->] {
        for u in [edge r ->:UsesRecipe:-> s] {
            out.append(
                UseView(
                    kind="recipe",
                    id=jid(s),
                    name=s.name,
                    qty=u.servings,
                    unit="serving" if u.servings == 1.0 else "servings",
                    cost=u.servings * serving_cost(s),
                    allergens=allergens_of(s),
                ),
            );
        }
    }
    return out;
}

impl list_recipes -> list[RecipeSummary] {
    found = [summary(r) for r in [root --> [?:Recipe]]];
    return sorted(found, key=lambda (v: RecipeSummary) -> str { v.name.lower() });
}

impl get_recipe(id: str) -> RecipeDetail | None {
    r = find_recipe(id);
    if r is None {
        return None;
    }
    batch = batch_cost(r);
    return RecipeDetail(
        id=id,
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses_of(r),
        batch_cost=batch,
        cost_per_serving=batch / float(max(r.servings, 1)),
        allergens=allergen_sources(r),
        used_in=used_in(r),
    );
}

impl save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    problem = check_recipe(id, name, servings);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if id == "" {
        made = root ++> Recipe(name=name.strip(), servings=servings, steps=clean_steps(steps));
        return Outcome(ok=True, id=jid(made));
    }
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not in your collection.");
    }
    r.name = name.strip();
    r.servings = servings;
    r.steps = clean_steps(steps);
    return Outcome(ok=True, id=id);
}

impl delete_recipe(id: str) -> Outcome {
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not in your collection.");
    }
    users = sorted([p.name for p in [r <-:UsesRecipe:<-]]);
    if len(users) > 0 {
        return Outcome(
            ok=False,
            error=f"{r.name} is used in {', '.join(users)}. Take it out of those recipes first.",
        );
    }
    if len([r <-:Plans:<-]) > 0 {
        return Outcome(
            ok=False, error=f"{r.name} is on your week plan. Take it off the plan first."
        );
    }
    remove(r);
    return Outcome(ok=True, id=id);
}

impl set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not in your collection.");
    }
    if qty <= 0.0 {
        return Outcome(ok=False, error="The quantity must be more than zero.");
    }
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        if i is None {
            return Outcome(ok=False, error="That ingredient is not in your larder.");
        }
        kept = [edge r ->:UsesIngredient:-> i];
        if len(kept) > 0 {
            kept[0].qty = qty;
        } else {
            r +>:UsesIngredient(qty=qty):+> i;
        }
        return Outcome(ok=True, id=recipe_id);
    }
    if kind == "recipe" {
        s = find_recipe(target_id);
        if s is None {
            return Outcome(ok=False, error="That recipe is not in your collection.");
        }
        loop = loop_if_used(r, s);
        if len(loop) > 0 {
            return Outcome(
                ok=False,
                error=f"{r.name} can't use {s.name}: that would make a loop, {' → '.join(loop)}.",
            );
        }
        held = [edge r ->:UsesRecipe:-> s];
        if len(held) > 0 {
            held[0].servings = qty;
        } else {
            r +>:UsesRecipe(servings=qty):+> s;
        }
        return Outcome(ok=True, id=recipe_id);
    }
    return Outcome(ok=False, error="A recipe uses an ingredient or another recipe.");
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not in your collection.");
    }
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        if i is not None {
            r del ->:UsesIngredient:-> i;
        }
    } else {
        s = find_recipe(target_id);
        if s is not None {
            r del ->:UsesRecipe:-> s;
        }
    }
    return Outcome(ok=True, id=recipe_id);
}
