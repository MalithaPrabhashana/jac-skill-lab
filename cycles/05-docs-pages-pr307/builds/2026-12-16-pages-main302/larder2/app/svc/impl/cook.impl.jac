impl FindPath.step with Recipe entry {
    if jid(here) == self.goal {
        self.found = True;
        disengage;
    }
    fresh: list[Recipe] = [];
    for nxt in [here ->:UsesRecipe:->] {
        key = jid(nxt);
        if key not in self.parents {
            self.parents[key] = jid(here);
            self.names[key] = nxt.name;
            fresh.append(nxt);
        }
    }
    visit fresh;
}

impl UsedBy.step with Recipe entry {
    fresh: list[Recipe] = [];
    for user in [here <-:UsesRecipe:<-] {
        key = jid(user);
        if key != self.start and key not in self.parents {
            self.parents[key] = jid(here);
            self.names[key] = user.name;
            self.order.append(key);
            fresh.append(user);
        }
    }
    visit fresh;
}

impl ingredient_uses(r: Recipe) -> list[IngredientUse] {
    out: list[IngredientUse] = [];
    seen: set[str] = set();
    for i in [r ->:UsesIngredient:->] {
        if jid(i) not in seen {
            seen.add(jid(i));
            for e in [edge r ->:UsesIngredient:-> i] {
                out.append(IngredientUse(link=e, item=i));
            }
        }
    }
    return out;
}

impl recipe_uses(r: Recipe) -> list[RecipeUse] {
    out: list[RecipeUse] = [];
    seen: set[str] = set();
    for s in [r ->:UsesRecipe:->] {
        if jid(s) not in seen {
            seen.add(jid(s));
            for e in [edge r ->:UsesRecipe:-> s] {
                out.append(RecipeUse(link=e, item=s));
            }
        }
    }
    return out;
}

impl expand_into(r: Recipe, batches: float, into: dict[str, Need], depth: int = 0) {
    if depth > 64 {
        return;
    }
    for u in ingredient_uses(r) {
        key = jid(u.item);
        had = into[key].qty if key in into else 0.0;
        into[key] = Need(item=u.item, qty=had + u.link.qty * batches);
    }
    for ru in recipe_uses(r) {
        expand_into(
            ru.item, batches * ru.link.servings / max(ru.item.servings, 1), into, depth + 1
        );
    }
}

impl expand(r: Recipe, batches: float = 1.0) -> list[Need] {
    into: dict[str, Need] = {};
    expand_into(r, batches, into);
    return list(into.values());
}

impl batch_cost(r: Recipe) -> float {
    return sum([n.qty * n.item.price for n in expand(r)]);
}

impl serving_cost(r: Recipe) -> float {
    return batch_cost(r) / max(r.servings, 1);
}

impl deep_allergens(r: Recipe) -> list[str] {
    held: set[str] = set();
    for n in expand(r) {
        for a in n.item.allergens {
            held.add(a);
        }
    }
    return [a for a in ALLERGENS if a in held];
}

impl collect_paths(
    top: Recipe, at: Recipe, chain: list[str], found: dict[str, list[AllergenPath]], depth: int
) {
    if depth > 64 {
        return;
    }
    for u in ingredient_uses(at) {
        for a in u.item.allergens {
            path = AllergenPath(via_id=jid(top), via=top.name, chain=chain, ingredient=u.item.name);
            known = found.get(a, []);
            if len(known) < 40
                and not any([
                    p.via_id == path.via_id
                        and p.chain == path.chain
                        and p.ingredient == path.ingredient
                    for p in known
                ])
            {
                found[a] = known + [path];
            }
        }
    }
    for ru in recipe_uses(at) {
        collect_paths(top, ru.item, chain + [ru.item.name], found, depth + 1);
    }
}

impl allergen_paths(r: Recipe) -> list[AllergenView] {
    found: dict[str, list[AllergenPath]] = {};
    for u in ingredient_uses(r) {
        for a in u.item.allergens {
            found[a] = found.get(a, []) + [
                AllergenPath(via_id="", via="", chain=[], ingredient=u.item.name),
            ];
        }
    }
    for ru in recipe_uses(r) {
        collect_paths(ru.item, ru.item, [ru.item.name], found, 1);
    }
    return [AllergenView(allergen=a, paths=found[a]) for a in ALLERGENS if a in found];
}

impl loop_through(user: Recipe, used: Recipe) -> list[str] {
    if jid(user) == jid(used) {
        return [user.name, user.name];
    }
    walk = used spawn FindPath(
        goal=jid(user), parents={jid(used): ""}, names={jid(used): used.name}
    );
    if not walk.found {
        return [];
    }
    chain: list[str] = [];
    key = jid(user);
    while key != "" {
        chain = [walk.names.get(key, user.name)] + chain;
        key = walk.parents[key];
    }
    return [user.name] + chain;
}

impl users_of(r: Recipe) -> list[UsedInView] {
    walk = r spawn UsedBy(start=jid(r));
    out: list[UsedInView] = [];
    for key in walk.order {
        through: list[str] = [];
        step = walk.parents[key];
        while step != jid(r) {
            through = through + [walk.names[step]];
            step = walk.parents[step];
        }
        out.append(
            UsedInView(id=key, name=walk.names[key], direct=len(through) == 0, through=through)
        );
    }
    return out;
}

impl recipes_using(i: Ingredient) -> list[Recipe] {
    return [i <-:UsesIngredient:<-];
}
