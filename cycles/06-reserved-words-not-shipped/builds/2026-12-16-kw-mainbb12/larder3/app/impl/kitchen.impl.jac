impl clean_allergens(given: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in given];
}

impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=list(i.allergens),
        used_in=sorted([r.name for r in [i <-:UsesIngredient:<-]]),
    );
}

impl batch_cost(r: Recipe) -> float {
    total = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        total += e.quantity * i.price;
    }
    for u in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [u -->][0];
        total += u.servings * serving_cost(sub);
    }
    return total;
}

impl serving_cost(r: Recipe) -> float {
    return batch_cost(r) / max(r.servings, 1);
}

impl allergen_hits(r: Recipe, trail: list[str]) -> list[AllergenHit] {
    hits: list[AllergenHit] = [];
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            hits.append(AllergenHit(allergen=a, ingredient=i.name, via=trail));
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        if sub.name not in trail {
            hits.extend(allergen_hits(sub, trail + [sub.name]));
        }
    }
    return hits;
}

impl allergens_of(r: Recipe) -> list[AllergenView] {
    hits = allergen_hits(r, []);
    views: list[AllergenView] = [];
    for a in ALLERGENS {
        seen: set[str] = set();
        sources: list[AllergenPath] = [];
        for h in hits {
            key = " > ".join(h.via + [h.ingredient]);
            if h.allergen == a and key not in seen {
                seen.add(key);
                sources.append(AllergenPath(ingredient=h.ingredient, via=h.via));
            }
        }
        if sources {
            views.append(AllergenView(allergen=a, sources=sources));
        }
    }
    return views;
}

impl path_down(start: Recipe, goal: Recipe) -> list[Recipe] {
    if start == goal {
        return [start];
    }
    for sub in [start ->:UsesRecipe:->] {
        rest = path_down(sub, goal);
        if rest {
            return [start] + rest;
        }
    }
    return [];
}

impl loop_through(parent: Recipe, child: Recipe) -> list[str] {
    back = path_down(child, parent);
    if not back {
        return [];
    }
    return [parent.name] + [x.name for x in back];
}

impl UsedIn.climb with Recipe entry {
    here_id = jid(here);
    if here_id not in self.depth {
        self.depth[here_id] = 0;
    }
    level = self.depth[here_id];
    for up in [here <-:UsesRecipe:<-] {
        up_id = jid(up);
        if up_id not in self.depth {
            self.depth[up_id] = level + 1;
            self.found.append(UsedInView(id=up_id, name=up.name, depth=level + 1));
            visit up;
        }
    }
}

impl used_in(r: Recipe) -> list[UsedInView] {
    w = r spawn UsedIn();
    return sorted(
        w.found, key=lambda (u: UsedInView) -> tuple[int, str] { (u.depth, u.name.lower()) }
    );
}

impl uses_of(r: Recipe) -> list[UseView] {
    uses: list[UseView] = [];
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        uses.append(
            UseView(
                kind="ingredient",
                id=jid(i),
                name=i.name,
                quantity=e.quantity,
                unit=i.unit,
                cost=e.quantity * i.price,
                allergens=list(i.allergens),
            ),
        );
    }
    for u in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [u -->][0];
        uses.append(
            UseView(
                kind="recipe",
                id=jid(sub),
                name=sub.name,
                quantity=u.servings,
                unit="servings",
                cost=u.servings * serving_cost(sub),
                allergens=[v.allergen for v in allergens_of(sub)],
            ),
        );
    }
    return uses;
}

impl recipe_detail(r: Recipe) -> RecipeDetail {
    total = batch_cost(r);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=uses_of(r),
        total_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergens_of(r),
        used_in=used_in(r),
    );
}

impl recipe_summary(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=serving_cost(r),
        allergens=[v.allergen for v in allergens_of(r)],
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
    );
}

impl expand(r: Recipe, servings: float, need: dict[str, float], found: dict[str, Ingredient]) {
    factor = servings / max(r.servings, 1);
    for e in [edge r ->:UsesIngredient:->] {
        i: Ingredient = [e -->][0];
        key = jid(i);
        found[key] = i;
        need[key] = need.get(key, 0.0) + e.quantity * factor;
    }
    for u in [edge r ->:UsesRecipe:->] {
        sub: Recipe = [u -->][0];
        expand(sub, u.servings * factor, need, found);
    }
}

impl shopping_for(plans: list[tuple[Recipe, float]]) -> ShoppingList {
    need: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    for (r, servings) in plans {
        expand(r, servings, need, found);
    }
    items: list[ShoppingItem] = [];
    for (key, qty) in need.items() {
        i = found[key];
        items.append(
            ShoppingItem(id=key, name=i.name, unit=i.unit, quantity=qty, cost=qty * i.price)
        );
    }
    items = sorted(items, key=lambda (s: ShoppingItem) -> str { s.name.lower() });
    return ShoppingList(items=items, total=sum([s.cost for s in items]), meals=len(plans));
}
