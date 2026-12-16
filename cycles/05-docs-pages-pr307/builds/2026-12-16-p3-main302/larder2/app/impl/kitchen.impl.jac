impl find_ingredient(id: str) -> Ingredient | None {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    return None;
}

impl ingredient_named(called: str) -> Ingredient | None {
    wanted = called.strip().lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.lower() == wanted {
            return i;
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

impl recipe_named(called: str) -> Recipe | None {
    wanted = called.strip().lower();
    for r in [root --> [?:Recipe]] {
        if r.name.lower() == wanted {
            return r;
        }
    }
    return None;
}

impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=[a for a in ALLERGENS if a in i.allergens],
        used_in=sorted([r.name for r in [i <-:UsesIngredient:<-]]),
    );
}

impl UsedIn.climb with Recipe entry {
    key = jid(here);
    if key in self.seen {
        return;
    }
    self.seen.append(key);
    if key != self.start {
        report here;
    }
    visit [here <-:UsesRecipe:<-];
}

impl used_in(r: Recipe) -> list[RecipeRef] {
    direct = [jid(p) for p in [r <-:UsesRecipe:<-]];
    w = r spawn UsedIn(start=jid(r));
    refs = [RecipeRef(id=jid(p), name=p.name, direct=jid(p) in direct) for p in w.reports];
    return sorted(
        refs, key=lambda (x: RecipeRef) -> str { ("0" if x.direct else "1") + x.name.lower() }
    );
}

impl path_down(top: Recipe, target: Recipe, seen: list[str]) -> list[Recipe] {
    if jid(top) == jid(target) {
        return [top];
    }
    for c in [top ->:UsesRecipe:->] {
        if jid(c) not in seen {
            seen.append(jid(c));
            rest = path_down(c, target, seen);
            if len(rest) > 0 {
                return [top] + rest;
            }
        }
    }
    return [];
}

impl loop_if_used(parent: Recipe, child: Recipe) -> list[str] {
    back = path_down(child, parent, []);
    if len(back) == 0 {
        return [];
    }
    return [parent.name] + [r.name for r in back];
}

impl batch_cost(r: Recipe) -> float {
    total = 0.0;
    for i in [r ->:UsesIngredient:->] {
        for e in [edge r ->:UsesIngredient:-> i] {
            total += e.qty * i.price;
        }
    }
    for s in [r ->:UsesRecipe:->] {
        for u in [edge r ->:UsesRecipe:-> s] {
            total += u.servings * serving_cost(s);
        }
    }
    return total;
}

impl serving_cost(r: Recipe) -> float {
    return batch_cost(r) / float(max(r.servings, 1));
}

impl allergen_paths(r: Recipe) -> dict[str, list[list[str]]] {
    found: dict[str, list[list[str]]] = {};
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            found[a] = found.get(a, []) + [[i.name]];
        }
    }
    for s in [r ->:UsesRecipe:->] {
        for (a, paths) in allergen_paths(s).items() {
            found[a] = found.get(a, []) + [[s.name] + p for p in paths];
        }
    }
    return found;
}

impl allergen_sources(r: Recipe) -> list[AllergenSource] {
    found = allergen_paths(r);
    out: list[AllergenSource] = [];
    for a in ALLERGENS {
        if a in found {
            paths = found[a];
            recipes: list[str] = [];
            for p in paths {
                if len(p) > 1 and p[0] not in recipes {
                    recipes.append(p[0]);
                }
            }
            out.append(
                AllergenSource(
                    allergen=a,
                    direct=any([len(p) == 1 for p in paths]),
                    recipes=recipes,
                    paths=paths,
                ),
            );
        }
    }
    return out;
}

impl allergens_of(r: Recipe) -> list[str] {
    found = allergen_paths(r);
    return [a for a in ALLERGENS if a in found];
}

impl expand(r: Recipe, batches: float, into: dict[str, float]) {
    for i in [r ->:UsesIngredient:->] {
        for e in [edge r ->:UsesIngredient:-> i] {
            into[jid(i)] = into.get(jid(i), 0.0) + e.qty * batches;
        }
    }
    for s in [r ->:UsesRecipe:->] {
        for u in [edge r ->:UsesRecipe:-> s] {
            expand(s, batches * u.servings / float(max(s.servings, 1)), into);
        }
    }
}
