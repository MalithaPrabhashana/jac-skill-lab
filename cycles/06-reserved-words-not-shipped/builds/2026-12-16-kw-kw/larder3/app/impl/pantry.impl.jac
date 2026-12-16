impl ingredients -> list[Ingredient] {
    return sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
}

impl find_ingredient(id: str) -> Ingredient {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    raise RemoteRejected(detail="That ingredient is not in your larder.");
}

impl ingredient_named(name: str) -> Ingredient | None {
    key = name.strip().lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.lower() == key {
            return i;
        }
    }
    return None;
}

impl clean_name(name: str, what: str) -> str {
    n = " ".join(name.split());
    if n == "" {
        raise RemoteRejected(detail=f"Give the {what} a name.");
    }
    if len(n) > 80 {
        raise RemoteRejected(detail=f"The {what}'s name is too long: 80 characters at most.");
    }
    return n;
}

impl check_ingredient(name: str, unit: str, price: float, allergens: list[str], id: str) -> str {
    n = clean_name(name, "ingredient");
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit is g, ml or piece.");
    }
    if price < 0.0 {
        raise RemoteRejected(detail="The price can't be below zero.");
    }
    for a in allergens {
        if a not in ALLERGENS {
            raise RemoteRejected(detail=f"'{a}' is not an allergen Larder knows.");
        }
    }
    same = ingredient_named(n);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"Your larder already has {same.name}.");
    }
    return n;
}

impl ordered_allergens(found: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in found];
}

impl UsersOf.climb with Recipe entry {
    for p in [here <-:UsesRecipe:<-] {
        k = jid(p);
        if k not in self.seen {
            self.seen.add(k);
            self.via[k] = here.name;
            self.found.append(p);
            visit p;
        }
    }
}

impl recipes -> list[Recipe] {
    return sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
}

impl find_recipe(id: str) -> Recipe {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe is not in your larder.");
}

impl check_recipe(name: str, servings: int, id: str) -> str {
    n = clean_name(name, "recipe");
    if servings < 1 or servings > 1000 {
        raise RemoteRejected(detail="A recipe makes between 1 and 1000 servings.");
    }
    for r in [root --> [?:Recipe]] {
        if r.name.lower() == n.lower() and jid(r) != id {
            raise RemoteRejected(detail=f"You already have a recipe called {r.name}.");
        }
    }
    return n;
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [" ".join(s.split()) for s in steps if s.strip() != ""];
}

impl check_qty(qty: float) -> float {
    if qty <= 0.0 or qty > 1000000.0 {
        raise RemoteRejected(detail="The quantity is a number above zero.");
    }
    return qty;
}

impl path_down(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe] {
    if jid(start) == jid(goal) {
        return [start];
    }
    seen.add(jid(start));
    for s in [start ->:UsesRecipe:->] {
        if jid(s) not in seen {
            rest = path_down(s, goal, seen);
            if len(rest) > 0 {
                return [start] + rest;
            }
        }
    }
    return [];
}

impl loop_if_used(r: Recipe, sub: Recipe) -> list[str] {
    found = path_down(sub, r, set());
    if len(found) == 0 {
        return [];
    }
    return [r.name] + [x.name for x in found];
}

impl ingredient_qty(r: Recipe, i: Ingredient) -> float {
    total = 0.0;
    for e in [edge r ->:UsesIngredient:-> i] {
        total += e.qty;
    }
    return total;
}

impl recipe_qty(r: Recipe, s: Recipe) -> float {
    total = 0.0;
    for e in [edge r ->:UsesRecipe:-> s] {
        total += e.qty;
    }
    return total;
}

impl total_cost(r: Recipe, stack: set[str]) -> float {
    if jid(r) in stack {
        return 0.0;
    }
    inner = stack | {jid(r)};
    total = 0.0;
    for i in [r ->:UsesIngredient:->] {
        total += ingredient_qty(r, i) * i.price;
    }
    for s in [r ->:UsesRecipe:->] {
        total += recipe_qty(r, s) * total_cost(s, inner) / float(max(s.servings, 1));
    }
    return total;
}

impl serving_cost(r: Recipe) -> float {
    return total_cost(r, set()) / float(max(r.servings, 1));
}

impl allergen_paths(r: Recipe, path: list[str], stack: set[str], into: dict[str, list[list[str]]]) {
    if jid(r) in stack {
        return;
    }
    inner = stack | {jid(r)};
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            into[a] = into.get(a, []) + [path + [i.name]];
        }
    }
    for s in [r ->:UsesRecipe:->] {
        allergen_paths(s, path + [s.name], inner, into);
    }
}

impl allergens_of(r: Recipe) -> list[str] {
    into: dict[str, list[list[str]]] = {};
    allergen_paths(r, [], set(), into);
    return ordered_allergens(list(into.keys()));
}

impl users_of(r: Recipe) -> UsersOf {
    return r spawn UsersOf();
}

impl week -> list[Day] {
    have = [root --> [?:Day]];
    for n in range(7) {
        if len([d for d in have if d.index == n]) == 0 {
            have.append(root ++> Day(index=n));
        }
    }
    return sorted(
        [d for d in have if d.index >= 0 and d.index < 7], key=lambda (d: Day) -> int { d.index }
    );
}

impl expand(r: Recipe, servings: float, stack: set[str], into: dict[str, float]) {
    if jid(r) in stack {
        return;
    }
    inner = stack | {jid(r)};
    factor = servings / float(max(r.servings, 1));
    for i in [r ->:UsesIngredient:->] {
        into[jid(i)] = into.get(jid(i), 0.0) + ingredient_qty(r, i) * factor;
    }
    for s in [r ->:UsesRecipe:->] {
        expand(s, recipe_qty(r, s) * factor, inner, into);
    }
}
