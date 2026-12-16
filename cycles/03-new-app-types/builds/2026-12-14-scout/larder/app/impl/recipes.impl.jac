impl summary_of(r: Recipe) -> RecipeSummary {
    found = sorted({s.allergen for s in allergen_sources(r)});
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=batch_cost(r) / max(r.servings, 1),
        allergens=[a for a in ALLERGENS if a in found],
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
        used_in=len([r <-:UsesRecipe:<-]),
    );
}

impl detail_of(r: Recipe) -> RecipeDetail {
    lines: list[UseLine] = [];
    for e in [edge r ->:UsesIngredient:->] {
        ing = [e -->][0];
        lines.append(
            UseLine(
                kind="ingredient",
                id=jid(ing),
                name=ing.name,
                qty=e.qty,
                unit=ing.unit,
                cost=e.qty * ing.price,
                allergens=ing.allergens,
            ),
        );
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = [link -->][0];
        inside = sorted({s.allergen for s in allergen_sources(sub)});
        lines.append(
            UseLine(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                qty=link.qty,
                unit="serving" if link.qty == 1.0 else "servings",
                cost=link.qty * batch_cost(sub) / max(sub.servings, 1),
                allergens=[a for a in ALLERGENS if a in inside],
            ),
        );
    }
    total = batch_cost(r);
    sources = allergen_sources(r);
    order = {a: n for (n, a) in enumerate(ALLERGENS)};
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=lines,
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=sorted(
            sources,
            key=lambda (s: AllergenSource) -> str { f"{order.get(s.allergen, 99):02d}{s.via}" },
        ),
        used_in=users_of(r),
        unpriced=unpriced_in(r),
    );
}

impl loop_text(path: list[Recipe]) -> str {
    return " → ".join([p.name for p in path]);
}

impl list_recipes -> list[RecipeSummary] {
    found = [summary_of(r) for r in [root --> [?:Recipe]]];
    return sorted(found, key=lambda (s: RecipeSummary) -> str { s.name.lower() });
}

impl get_recipe(id: str) -> RecipeDetail | None {
    r = find_recipe(id);
    if r is None {
        return None;
    }
    return detail_of(r);
}

impl save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    title = clean_name(name);
    if title == "" {
        return Outcome(ok=False, message="Give the recipe a name.");
    }
    if servings < 1 {
        return Outcome(ok=False, message="A recipe makes at least 1 serving.");
    }
    kept = [s.strip() for s in steps if s.strip() != ""];
    same = recipe_named(title);
    if same is not None and jid(same) != id {
        return Outcome(ok=False, message=f"You already have a recipe called {same.name}.");
    }
    if id == "" {
        made = root ++> Recipe(name=title, servings=servings, steps=kept);
        return Outcome(ok=True, message=f"Created {title}.", id=jid(made));
    }
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, message="That recipe is not in your collection.");
    }
    r.name = title;
    r.servings = servings;
    r.steps = kept;
    return Outcome(ok=True, message=f"Saved {title}.", id=id);
}

impl delete_recipe(id: str) -> Outcome {
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, message="That recipe is not in your collection.");
    }
    users = [u.name for u in [r <-:UsesRecipe:<-]];
    if len(users) > 0 {
        return Outcome(
            ok=False,
            message=f"{r.name} is used in {', '.join(sorted(users))}. Remove it from there first.",
        );
    }
    name = r.name;
    planned = [item for item in [r <-:Cooks:<-]];
    for item in planned {
        remove(item);
    }
    remove(r);
    note = f" and took it off {len(planned)} planned day{'' if len(planned) == 1 else 's'}"
        if len(planned) > 0
        else "";
    return Outcome(ok=True, message=f"Deleted {name}{note}.");
}

impl add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, message="That recipe is not in your collection.");
    }
    if qty <= 0 {
        return Outcome(ok=False, message="The quantity must be more than zero.");
    }
    if kind == "ingredient" {
        ing = find_ingredient(target_id);
        if ing is None {
            return Outcome(ok=False, message="That ingredient is not in your larder.");
        }
        r del ->:UsesIngredient:-> ing;
        r +>:UsesIngredient(qty=qty):+> ing;
        return Outcome(ok=True, message=f"{r.name} uses {qty:g} {ing.unit} of {ing.name}.");
    }
    if kind != "recipe" {
        return Outcome(ok=False, message="A recipe uses an ingredient or another recipe.");
    }
    sub = find_recipe(target_id);
    if sub is None {
        return Outcome(ok=False, message="That recipe is not in your collection.");
    }
    back = path_between(sub, r);
    if len(back) > 0 {
        return Outcome(
            ok=False,
            message=f"{r.name} can't use {sub.name}: that would make a loop, "
                f"{loop_text([r] + back)}.",
        );
    }
    r del ->:UsesRecipe:-> sub;
    r +>:UsesRecipe(qty=qty):+> sub;
    unit = "serving" if qty == 1.0 else "servings";
    return Outcome(ok=True, message=f"{r.name} uses {qty:g} {unit} of {sub.name}.");
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, message="That recipe is not in your collection.");
    }
    if kind == "ingredient" {
        ing = find_ingredient(target_id);
        if ing is not None {
            r del ->:UsesIngredient:-> ing;
            return Outcome(ok=True, message=f"Removed {ing.name}.");
        }
    } elif kind == "recipe" {
        sub = find_recipe(target_id);
        if sub is not None {
            r del ->:UsesRecipe:-> sub;
            return Outcome(ok=True, message=f"Removed {sub.name}.");
        }
    }
    return Outcome(ok=False, message="That is not used in this recipe.");
}
