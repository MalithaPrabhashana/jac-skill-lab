impl clean_name(raw: str) -> str {
    return " ".join(raw.split());
}

impl clean_allergens(given: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in given];
}

impl find_ingredient(id: str) -> Ingredient | None {
    for ing in [root --> [?:Ingredient]] {
        if jid(ing) == id {
            return ing;
        }
    }
    return None;
}

impl ingredient_named(name: str) -> Ingredient | None {
    wanted = clean_name(name).lower();
    for ing in [root --> [?:Ingredient]] {
        if ing.name.lower() == wanted {
            return ing;
        }
    }
    return None;
}

impl find_recipe(id: str) -> Recipe | None {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    return None;
}

impl recipe_named(name: str) -> Recipe | None {
    wanted = clean_name(name).lower();
    for r in [root --> [?:Recipe]] {
        if r.name.lower() == wanted {
            return r;
        }
    }
    return None;
}

impl Downstream.step with Recipe entry {
    me = jid(here);
    for nxt in [here ->:UsesRecipe:->] {
        key = jid(nxt);
        if key not in self.found {
            self.found[key] = nxt;
            self.came_from[key] = me;
            visit nxt;
        }
    }
}

impl Upstream.step with Recipe entry {
    me = jid(here);
    for user in [here <-:UsesRecipe:<-] {
        key = jid(user);
        if key != self.start and key not in self.found {
            self.found[key] = user;
            self.leads_to[key] = me;
            visit user;
        }
    }
}

impl path_between(start: Recipe, goal: Recipe) -> list[Recipe] {
    if start is goal {
        return [start];
    }
    w = start spawn Downstream(found={jid(start): start});
    key = jid(goal);
    if key not in w.found {
        return [];
    }
    path: list[Recipe] = [];
    while key != jid(start) {
        path = [w.found[key]] + path;
        key = w.came_from[key];
    }
    return [start] + path;
}

impl users_of(r: Recipe) -> list[RecipeRef] {
    w = r spawn Upstream(start=jid(r));
    refs: list[RecipeRef] = [];
    for (key, user) in w.found.items() {
        chain = [user.name];
        step = w.leads_to[key];
        while step != jid(r) {
            chain = chain + [w.found[step].name];
            step = w.leads_to[step];
        }
        refs.append(
            RecipeRef(id=key, name=user.name, direct=len(chain) == 1, path=chain + [r.name])
        );
    }
    return sorted(
        refs, key=lambda (x: RecipeRef) -> str { ("0" if x.direct else "1") + x.name.lower() }
    );
}

impl add_amounts(
    r: Recipe, batches: float, into: dict[str, float], seen: dict[str, Ingredient], depth: int = 0
) {
    if depth > MAX_DEPTH {
        return;
    }
    for e in [edge r ->:UsesIngredient:->] {
        ing = [e -->][0];
        key = jid(ing);
        seen[key] = ing;
        into[key] = into.get(key, 0.0) + e.qty * batches;
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = [link -->][0];
        add_amounts(sub, batches * link.qty / max(sub.servings, 1), into, seen, depth + 1);
    }
}

impl batch_cost(r: Recipe) -> float {
    amounts: dict[str, float] = {};
    seen: dict[str, Ingredient] = {};
    add_amounts(r, 1.0, amounts, seen);
    total = 0.0;
    for (key, amount) in amounts.items() {
        total += amount * seen[key].price;
    }
    return total;
}

impl unpriced_in(r: Recipe) -> list[str] {
    amounts: dict[str, float] = {};
    seen: dict[str, Ingredient] = {};
    add_amounts(r, 1.0, amounts, seen);
    return sorted([ing.name for ing in seen.values() if ing.price <= 0.0]);
}

impl allergen_sources(r: Recipe) -> list[AllergenSource] {
    found: list[AllergenSource] = [];
    keys: set[str] = set();
    for e in [edge r ->:UsesIngredient:->] {
        ing = [e -->][0];
        for a in ing.allergens {
            mark = a + "|" + ing.name;
            if mark not in keys {
                keys.add(mark);
                found.append(AllergenSource(allergen=a, via="", path=[], ingredient=ing.name));
            }
        }
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = [link -->][0];
        for inner in allergen_sources(sub) {
            mark = inner.allergen
                + "|"
                + sub.name
                + ">"
                + ">".join(inner.path)
                + "|"
                + inner.ingredient;
            if mark not in keys {
                keys.add(mark);
                found.append(
                    AllergenSource(
                        allergen=inner.allergen,
                        via=sub.name,
                        path=[sub.name] + inner.path,
                        ingredient=inner.ingredient,
                    ),
                );
            }
        }
    }
    return found;
}
