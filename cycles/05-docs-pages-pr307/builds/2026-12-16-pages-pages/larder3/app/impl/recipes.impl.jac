impl check_recipe(name: str, servings: int, steps: list[str]) -> str {
    if name.strip() == "" {
        return "A recipe needs a name.";
    }
    if servings < 1 {
        return "A recipe makes at least 1 serving.";
    }
    if servings > 1000 {
        return "That's a lot of servings: keep it to 1000 or fewer.";
    }
    return "";
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl total_cost(r: Recipe, path: list[str]) -> float {
    if jid(r) in path {
        return 0.0;
    }
    inside = path + [jid(r)];
    cost = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        for i in [e -->] {
            cost += e.qty * i.price;
        }
    }
    for ue in [edge r ->:UsesRecipe:->] {
        for sub in [ue -->] {
            cost += ue.servings * total_cost(sub, inside) / max(sub.servings, 1);
        }
    }
    return cost;
}

impl per_serving(r: Recipe) -> float {
    return total_cost(r, []) / max(r.servings, 1);
}

impl allergen_paths(r: Recipe, path: list[str]) -> dict[str, list[list[str]]] {
    found: dict[str, list[list[str]]] = {};
    if jid(r) in path {
        return found;
    }
    inside = path + [jid(r)];
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            found[a] = found.get(a, []) + [[i.name]];
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        below = allergen_paths(sub, inside);
        for (a, trails) in below.items() {
            found[a] = found.get(a, []) + [[sub.name] + t for t in trails];
        }
    }
    return found;
}

impl allergens_of(r: Recipe) -> list[str] {
    found = allergen_paths(r, []);
    return [a for a in ALLERGENS if a in found];
}

impl allergen_sources(r: Recipe) -> list[AllergenSource] {
    found = allergen_paths(r, []);
    out: list[AllergenSource] = [];
    for a in ALLERGENS {
        if a not in found {
            continue;
        }
        direct: list[str] = [];
        via: list[str] = [];
        paths: list[str] = [];
        for t in found[a] {
            if len(t) == 1 {
                if t[0] not in direct {
                    direct.append(t[0]);
                }
            } elif t[0] not in via {
                via.append(t[0]);
            }
            shown = " › ".join(t);
            if shown not in paths {
                paths.append(shown);
            }
        }
        out.append(AllergenSource(allergen=a, direct=direct, recipes=via, paths=paths));
    }
    return out;
}

impl path_between(start: Recipe, goal: Recipe, seen: list[str]) -> list[Recipe] {
    if jid(start) == jid(goal) {
        return [start];
    }
    if jid(start) in seen {
        return [];
    }
    seen.append(jid(start));
    for sub in [start ->:UsesRecipe:->] {
        rest = path_between(sub, goal, seen);
        if len(rest) > 0 {
            return [start] + rest;
        }
    }
    return [];
}

impl loop_if_used(parent: Recipe, child: Recipe) -> list[str] {
    back = path_between(child, parent, []);
    if len(back) == 0 {
        return [];
    }
    return [parent.name] + [r.name for r in back];
}

impl users_of(r: Recipe) -> list[RecipeRef] {
    out: list[RecipeRef] = [];
    seen: list[str] = [jid(r)];
    frontier: list[Hop] = [Hop(at=r, trail=[])];
    while len(frontier) > 0 {
        hop = frontier.pop(0);
        for p in [hop.at <-:UsesRecipe:<-] {
            if jid(p) in seen {
                continue;
            }
            seen.append(jid(p));
            trail = hop.trail if len(hop.trail) > 0 else [];
            out.append(
                RecipeRef(
                    id=jid(p),
                    name=p.name,
                    direct=len(trail) == 0,
                    path=" › ".join([p.name] + trail + [r.name]),
                ),
            );
            frontier.append(Hop(at=p, trail=[p.name] + trail));
        }
    }
    return out;
}

impl summary(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=per_serving(r),
        allergens=allergens_of(r),
        uses=len([r -->]),
    );
}

impl detail(r: Recipe) -> RecipeDetail {
    uses: list[UseView] = [];
    for e in [edge r ->:UsesIngredient:->] {
        for i in [e -->] {
            uses.append(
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
    for ue in [edge r ->:UsesRecipe:->] {
        for sub in [ue -->] {
            uses.append(
                UseView(
                    kind="recipe",
                    id=jid(sub),
                    name=sub.name,
                    qty=ue.servings,
                    unit="serving" if ue.servings == 1 else "servings",
                    cost=ue.servings * per_serving(sub),
                    allergens=allergens_of(sub),
                ),
            );
        }
    }
    total = total_cost(r, []);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=r.steps,
        uses=uses,
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergen_sources(r),
        used_in=users_of(r),
    );
}

impl needs_of(r: Recipe, servings: float, path: list[str]) -> dict[str, float] {
    found: dict[str, float] = {};
    if jid(r) in path {
        return found;
    }
    inside = path + [jid(r)];
    scale = servings / max(r.servings, 1);
    for e in [edge r ->:UsesIngredient:->] {
        for i in [e -->] {
            found[jid(i)] = found.get(jid(i), 0.0) + e.qty * scale;
        }
    }
    for ue in [edge r ->:UsesRecipe:->] {
        for sub in [ue -->] {
            below = needs_of(sub, ue.servings * scale, inside);
            for (k, v) in below.items() {
                found[k] = found.get(k, 0.0) + v;
            }
        }
    }
    return found;
}

impl list_recipes -> list[RecipeSummary] {
    found = sorted(my_recipes(), key=lambda (r: Recipe) -> str { r.name.lower() });
    return [summary(r) for r in found];
}

impl recipe_detail(id: str) -> RecipeDetail | None {
    r = find_recipe(id);
    if r is None {
        return None;
    }
    return detail(r);
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> Outcome {
    problem = check_recipe(name, servings, steps);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    if recipe_named(name) is not None {
        return Outcome(ok=False, error=f"You already have a recipe called '{name.strip()}'.");
    }
    made = Recipe(name=name.strip(), servings=servings, steps=clean_steps(steps));
    root ++> made;
    return Outcome(ok=True, id=jid(made));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome {
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    problem = check_recipe(name, servings, steps);
    if problem != "" {
        return Outcome(ok=False, error=problem);
    }
    same = recipe_named(name);
    if same is not None and jid(same) != id {
        return Outcome(ok=False, error=f"You already have a recipe called '{name.strip()}'.");
    }
    r.name = name.strip();
    r.servings = servings;
    r.steps = clean_steps(steps);
    return Outcome(ok=True, id=id);
}

impl delete_recipe(id: str) -> Outcome {
    r = find_recipe(id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    users = [p.name for p in [r <-:UsesRecipe:<-]];
    if len(users) > 0 {
        return Outcome(
            ok=False,
            error=f"{r.name} is used in {', '.join(users)}. Take it out of those recipes first.",
        );
    }
    for p in [r <-:Cooks:<-] {
        remove(p);
    }
    remove(r);
    return Outcome(ok=True, id=id);
}

impl add_use(recipe_id: str, target_id: str, qty: float) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    if qty <= 0 {
        return Outcome(ok=False, error="The quantity must be more than 0.");
    }
    i = find_ingredient(target_id);
    if i is not None {
        for e in [edge r ->:UsesIngredient:->] {
            if jid([e -->][0]) == target_id {
                e.qty = qty;
                return Outcome(ok=True, id=target_id);
            }
        }
        r +>:UsesIngredient(qty=qty):+> i;
        return Outcome(ok=True, id=target_id);
    }
    sub = find_recipe(target_id);
    if sub is None {
        return Outcome(ok=False, error="That ingredient or recipe is not one of yours.");
    }
    loop = loop_if_used(r, sub);
    if len(loop) > 0 {
        if len(loop) == 2 {
            return Outcome(ok=False, error=f"{r.name} can't use itself.");
        }
        return Outcome(
            ok=False,
            error=f"That would make a loop: {' → '.join(loop)}. A recipe can't contain itself.",
        );
    }
    for ue in [edge r ->:UsesRecipe:->] {
        if jid([ue -->][0]) == target_id {
            ue.servings = qty;
            return Outcome(ok=True, id=target_id);
        }
    }
    r +>:UsesRecipe(servings=qty):+> sub;
    return Outcome(ok=True, id=target_id);
}

impl remove_use(recipe_id: str, target_id: str) -> Outcome {
    r = find_recipe(recipe_id);
    if r is None {
        return Outcome(ok=False, error="That recipe is not one of yours.");
    }
    for e in [edge r ->:UsesIngredient:->] {
        if jid([e -->][0]) == target_id {
            del e;
            return Outcome(ok=True, id=target_id);
        }
    }
    for ue in [edge r ->:UsesRecipe:->] {
        if jid([ue -->][0]) == target_id {
            del ue;
            return Outcome(ok=True, id=target_id);
        }
    }
    return Outcome(ok=False, error="The recipe doesn't use that.");
}
