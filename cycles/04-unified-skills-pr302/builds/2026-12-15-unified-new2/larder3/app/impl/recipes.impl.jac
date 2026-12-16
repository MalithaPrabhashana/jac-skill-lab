impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl check_recipe(name: str, servings: int) -> str {
    if name.strip() == "" {
        return "Give the recipe a name.";
    }
    if len(name.strip()) > 100 {
        return "Keep the name under 100 characters.";
    }
    if servings < 1 or servings > 1000 {
        return "Servings must be a whole number from 1 to 1000.";
    }
    return "";
}

impl summary_of(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=per_serving(r, cost_of(r)),
        allergens=allergens_of(r),
        uses=len(ingredient_uses(r)) + len(recipe_uses(r)),
        used_in=len(users_of(r)),
    );
}

impl list_recipes -> list[RecipeSummary] {
    return [summary_of(r) for r in my_recipes()];
}

impl recipe_choices -> list[Choice] {
    return [Choice(id=jid(r), name=r.name, unit="servings") for r in my_recipes()];
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> Outcome {
    problem = check_recipe(name, servings);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if find_recipe_named(name) is not None {
        return Outcome(ok=False, error=f"You already have a recipe called '{name.strip()}'.");
    }
    made = root ++> Recipe(name=name.strip(), servings=servings, steps=clean_steps(steps));
    return Outcome(ok=True, id=jid(made));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    found = find_recipe(id);
    if found is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    problem = check_recipe(name, servings);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    same = find_recipe_named(name);
    if same is not None and jid(same) != id {
        return Outcome(ok=False, error=f"You already have a recipe called '{name.strip()}'.");
    }
    found.name = name.strip();
    found.servings = servings;
    found.steps = clean_steps(steps);
    return Outcome(ok=True, id=id);
}

impl delete_recipe(id: str) -> Outcome {
    found = find_recipe(id);
    if found is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    users = sorted([u.name for u in [found <-:UsesRecipe:<-]]);
    if len(users) > 0 {
        return Outcome(
            ok=False,
            error=f"'{found.name}' is used by "
                + ", ".join(users)
                + ". Remove it from those recipes first.",
        );
    }
    for p in [found <-:Plans:<-] {
        remove(p);
    }
    remove(found);
    return Outcome(ok=True, id=id);
}

impl add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    if qty <= 0 {
        return Outcome(ok=False, error="The quantity must be more than 0.");
    }
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        if i is None {
            return Outcome(ok=False, error="That ingredient is not in your larder.");
        }
        r del ->:UsesIngredient:-> i;
        r +>:UsesIngredient(qty=qty):+> i;
        return Outcome(ok=True, id=recipe_id);
    }
    if kind == "recipe" {
        inner = find_recipe(target_id);
        if inner is None {
            return Outcome(ok=False, error="That recipe is not one of yours.");
        }
        loop = loop_if_used(r, inner);
        if len(loop) > 0 {
            what = (
                f"'{r.name}' can't use itself."
                    if jid(inner) == jid(r)
                    else f"'{r.name}' can't use '{inner.name}': '{inner.name}' already uses "
                        f"'{r.name}'"
                        + (" (through " + ", ".join(loop[2:-1]) + ")" if len(loop) > 3 else "")
                        + "."
            );
            return Outcome(
                ok=False, error=what + " That would make a loop: " + " → ".join(loop), loop=loop
            );
        }
        r del ->:UsesRecipe:-> inner;
        r +>:UsesRecipe(qty=qty):+> inner;
        return Outcome(ok=True, id=recipe_id);
    }
    return Outcome(ok=False, error="A recipe uses an ingredient or another recipe.");
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    if kind == "ingredient" {
        i = find_ingredient(target_id);
        if i is not None {
            r del ->:UsesIngredient:-> i;
        }
    } elif kind == "recipe" {
        inner = find_recipe(target_id);
        if inner is not None {
            r del ->:UsesRecipe:-> inner;
        }
    }
    return Outcome(ok=True, id=recipe_id);
}

impl get_recipe(id: str) -> RecipeDetail | None {
    r = find_recipe(id);
    if r is None {
        return None;
    }
    memo: dict[str, float] = {};
    uses: list[UseView] = [];
    for (i, q) in sorted(
        ingredient_uses(r), key=lambda (t: tuple[Ingredient, float]) -> str { t[0].name.lower() }
    ) {
        uses.append(
            UseView(
                kind="ingredient",
                id=jid(i),
                name=i.name,
                qty=q,
                unit=i.unit,
                cost=i.price * q,
                allergens=[a for a in ALLERGENS if a in i.allergens],
            ),
        );
    }
    for (s, q) in sorted(
        recipe_uses(r), key=lambda (t: tuple[Recipe, float]) -> str { t[0].name.lower() }
    ) {
        uses.append(
            UseView(
                kind="recipe",
                id=jid(s),
                name=s.name,
                qty=q,
                unit="servings" if q != 1.0 else "serving",
                cost=per_serving(s, total_cost(s, memo, set())) * q,
                allergens=allergens_of(s),
            ),
        );
    }
    total = total_cost(r, memo, set());
    paths = allergen_paths(r, []);
    sources: list[AllergenSource] = [];
    for a in ALLERGENS {
        if a in paths {
            direct = sorted({p[0] for p in paths[a] if len(p) == 1});
            via = sorted({p[0] for p in paths[a] if len(p) > 1});
            sources.append(
                AllergenSource(
                    allergen=a,
                    direct=direct,
                    via=via,
                    paths=[" → ".join([r.name] + p) for p in paths[a]],
                ),
            );
        }
    }
    used_in = [
        UsedInView(id=jid(u), name=u.name, direct=len(trail) == 2, path=" → ".join(trail))
        for (u, trail) in users_of(r)
    ];
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=uses,
        total_cost=total,
        cost_per_serving=per_serving(r, total),
        allergens=sources,
        used_in=used_in,
    );
}
