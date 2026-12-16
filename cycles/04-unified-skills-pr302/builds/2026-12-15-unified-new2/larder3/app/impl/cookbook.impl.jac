impl ingredient_uses(r: Recipe) -> list[tuple[Ingredient, float]] {
    out: list[tuple[Ingredient, float]] = [];
    for i in [r ->:UsesIngredient:->] {
        for e in [edge r ->:UsesIngredient:-> i] {
            out.append((i, e.qty));
        }
    }
    return out;
}

impl recipe_uses(r: Recipe) -> list[tuple[Recipe, float]] {
    out: list[tuple[Recipe, float]] = [];
    for s in [r ->:UsesRecipe:->] {
        for e in [edge r ->:UsesRecipe:-> s] {
            out.append((s, e.qty));
        }
    }
    return out;
}

impl per_serving(r: Recipe, total: float) -> float {
    return total / r.servings if r.servings > 0 else total;
}

impl total_cost(r: Recipe, memo: dict[str, float], stack: set[str]) -> float {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    if key in stack {
        return 0.0;
    }
    stack.add(key);
    acc = 0.0;
    for (i, q) in ingredient_uses(r) {
        acc += i.price * q;
    }
    for (s, q) in recipe_uses(r) {
        acc += per_serving(s, total_cost(s, memo, stack)) * q;
    }
    stack.discard(key);
    memo[key] = acc;
    return acc;
}

impl cost_of(r: Recipe) -> float {
    return total_cost(r, {}, set());
}

impl allergen_paths(r: Recipe, stack: list[str]) -> dict[str, list[list[str]]] {
    found: dict[str, list[list[str]]] = {};
    if jid(r) in stack {
        return found;
    }
    here_stack = stack + [jid(r)];
    for (i, q) in ingredient_uses(r) {
        for a in i.allergens {
            if a not in found {
                found[a] = [];
            }
            found[a].append([i.name]);
        }
    }
    for (s, q) in recipe_uses(r) {
        below = allergen_paths(s, here_stack);
        for (a, paths) in below.items() {
            if a not in found {
                found[a] = [];
            }
            for p in paths {
                if len(found[a]) < 40 {
                    found[a].append([s.name] + p);
                }
            }
        }
    }
    return found;
}

impl allergens_of(r: Recipe) -> list[str] {
    found = allergen_paths(r, []);
    return [a for a in ALLERGENS if a in found];
}

impl path_to(start: Recipe, target: Recipe, seen: set[str]) -> list[str] {
    if jid(start) == jid(target) {
        return [start.name];
    }
    if jid(start) in seen {
        return [];
    }
    seen.add(jid(start));
    for s in [start ->:UsesRecipe:->] {
        rest = path_to(s, target, seen);
        if len(rest) > 0 {
            return [start.name] + rest;
        }
    }
    return [];
}

impl loop_if_used(r: Recipe, inner: Recipe) -> list[str] {
    back = path_to(inner, r, set());
    if len(back) == 0 {
        return [];
    }
    return [r.name] + back;
}

impl users_of(r: Recipe) -> list[tuple[Recipe, list[str]]] {
    out: list[tuple[Recipe, list[str]]] = [];
    seen: set[str] = {jid(r)};
    queue: list[tuple[Recipe, list[str]]] = [(r, [r.name])];
    while len(queue) > 0 {
        (cur, trail) = queue.pop(0);
        for u in [cur <-:UsesRecipe:<-] {
            if jid(u) not in seen {
                seen.add(jid(u));
                path = [u.name] + trail;
                out.append((u, path));
                queue.append((u, path));
            }
        }
    }
    return out;
}

impl needs_of(r: Recipe, servings: float, into: dict[str, Need], stack: set[str]) {
    key = jid(r);
    if key in stack or r.servings <= 0 {
        return;
    }
    stack.add(key);
    scale = servings / r.servings;
    for (i, q) in ingredient_uses(r) {
        k = jid(i);
        if k in into {
            into[k].qty += q * scale;
        } else {
            into[k] = Need(ingredient=i, qty=q * scale);
        }
    }
    for (s, q) in recipe_uses(r) {
        needs_of(s, q * scale, into, stack);
    }
    stack.discard(key);
}
