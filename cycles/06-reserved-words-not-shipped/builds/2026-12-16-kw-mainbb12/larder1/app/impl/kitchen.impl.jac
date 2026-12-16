impl my_ingredient(id: str) -> Ingredient {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    raise RemoteRejected(detail="That ingredient is not in your larder.");
}

impl my_recipe(id: str) -> Recipe {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe is not in your larder.");
}

impl clean_allergens(given: list[str]) -> list[str] {
    for a in given {
        if a not in ALLERGENS {
            raise RemoteRejected(detail=f"'{a}' is not an allergen Larder knows.");
        }
    }
    return [a for a in ALLERGENS if a in given];
}

impl ingredient_view(i: Ingredient) -> IngredientView {
    return IngredientView(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=list(i.allergens),
        used_by=len([i <-:UsesIngredient:<-]),
    );
}

impl path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe] {
    if start is goal {
        return [start];
    }
    seen.add(jid(start));
    for sub in [start ->:UsesRecipe:->] {
        if jid(sub) not in seen {
            rest = path_between(sub, goal, seen);
            if len(rest) > 0 {
                return [start] + rest;
            }
        }
    }
    return [];
}

impl loop_if_used(r: Recipe, sub: Recipe) -> list[str] {
    if sub is r {
        return [r.name, r.name];
    }
    back = path_between(sub, r, set());
    if len(back) == 0 {
        return [];
    }
    return [r.name] + [x.name for x in back];
}

impl batch_cost(r: Recipe, memo: dict[str, float]) -> float {
    key = jid(r);
    if key in memo {
        return memo[key];
    }
    memo[key] = 0.0;
    total = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        i = [e -->][0];
        total += e.qty * i.price;
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = [link -->][0];
        total += link.qty * batch_cost(sub, memo) / max(sub.servings, 1);
    }
    memo[key] = total;
    return total;
}

impl cost_per_serving(r: Recipe) -> float {
    return batch_cost(r, {}) / max(r.servings, 1);
}

impl collect_sources(
    r: Recipe, path: list[str], found: list[tuple[str, str, list[str]]], depth: int
) {
    if depth > 64 {
        return;
    }
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            found.append((a, i.name, path));
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        collect_sources(sub, path + [sub.name], found, depth + 1);
    }
}

impl allergen_info(r: Recipe) -> list[AllergenInfo] {
    found: list[tuple[str, str, list[str]]] = [];
    collect_sources(r, [], found, 0);
    out: list[AllergenInfo] = [];
    for a in ALLERGENS {
        mine = [f for f in found if f[0] == a];
        if len(mine) == 0 {
            continue;
        }
        via: list[str] = [];
        sources: list[AllergenSource] = [];
        in_own = False;
        for (_, ing, path) in mine {
            if len(path) == 0 {
                in_own = True;
            } elif path[0] not in via {
                via.append(path[0]);
            }
            src = AllergenSource(ingredient=ing, path=path);
            if not any([s.ingredient == ing and s.path == path for s in sources]) {
                sources.append(src);
            }
        }
        out.append(AllergenInfo(allergen=a, in_own=in_own, via=via, sources=sources));
    }
    return out;
}

impl allergens_of(r: Recipe) -> list[str] {
    return [info.allergen for info in allergen_info(r)];
}

impl used_in(r: Recipe) -> list[RecipeRef] {
    direct = [p for p in [r <-:UsesRecipe:<-]];
    out = [RecipeRef(id=jid(p), name=p.name, direct=True) for p in direct];
    seen: set[str] = {jid(r)} | {jid(p) for p in direct};
    queue: list[Recipe] = list(direct);
    while len(queue) > 0 {
        cur = queue.pop(0);
        for p in [cur <-:UsesRecipe:<-] {
            if jid(p) not in seen {
                seen.add(jid(p));
                out.append(RecipeRef(id=jid(p), name=p.name, direct=False));
                queue.append(p);
            }
        }
    }
    return out;
}

impl recipe_summary(r: Recipe) -> RecipeSummary {
    return RecipeSummary(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=cost_per_serving(r),
        allergens=allergens_of(r),
        uses=len([r ->:UsesIngredient:->]) + len([r ->:UsesRecipe:->]),
    );
}

impl recipe_detail(r: Recipe) -> RecipeDetail {
    memo: dict[str, float] = {};
    uses: list[UseView] = [];
    for e in [edge r ->:UsesIngredient:->] {
        i = [e -->][0];
        uses.append(
            UseView(
                kind="ingredient",
                target_id=jid(i),
                name=i.name,
                qty=e.qty,
                unit=i.unit,
                cost=e.qty * i.price,
                allergens=list(i.allergens),
            ),
        );
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = [link -->][0];
        uses.append(
            UseView(
                kind="recipe",
                target_id=jid(sub),
                name=sub.name,
                qty=link.qty,
                unit="servings",
                cost=link.qty * batch_cost(sub, memo) / max(sub.servings, 1),
                allergens=allergens_of(sub),
            ),
        );
    }
    total = batch_cost(r, memo);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=uses,
        batch_cost=total,
        cost_per_serving=total / max(r.servings, 1),
        allergens=allergen_info(r),
        used_in=used_in(r),
    );
}

impl my_plan_entry(id: str) -> PlanEntry {
    for p in [root --> [?:PlanEntry]] {
        if jid(p) == id {
            return p;
        }
    }
    raise RemoteRejected(detail="That meal is not in your week plan.");
}

impl plan_items -> list[PlanItem] {
    out: list[PlanItem] = [];
    for p in [root --> [?:PlanEntry]] {
        for r in [p ->:Planned:->] {
            out.append(
                PlanItem(
                    id=jid(p),
                    day=p.day,
                    recipe_id=jid(r),
                    recipe_name=r.name,
                    servings=p.servings,
                    cost=cost_per_serving(r) * p.servings,
                    allergens=allergens_of(r),
                ),
            );
        }
    }
    return sorted(
        out, key=lambda (x: PlanItem) -> int { DAYS.index(x.day) if x.day in DAYS else 7 }
    );
}

impl expand(
    r: Recipe,
    factor: float,
    need: dict[str, float],
    dish: str,
    dishes: dict[str, list[str]],
    depth: int,
) {
    if depth > 64 {
        return;
    }
    for e in [edge r ->:UsesIngredient:->] {
        i = [e -->][0];
        key = jid(i);
        need[key] = need.get(key, 0.0) + e.qty * factor;
        if key not in dishes {
            dishes[key] = [];
        }
        if dish not in dishes[key] {
            dishes[key].append(dish);
        }
    }
    for link in [edge r ->:UsesRecipe:->] {
        sub = [link -->][0];
        expand(sub, factor * link.qty / max(sub.servings, 1), need, dish, dishes, depth + 1);
    }
}

impl shopping -> ShoppingList {
    need: dict[str, float] = {};
    dishes: dict[str, list[str]] = {};
    meals = 0;
    for p in [root --> [?:PlanEntry]] {
        for r in [p ->:Planned:->] {
            meals += 1;
            expand(r, p.servings / max(r.servings, 1), need, r.name, dishes, 0);
        }
    }
    lines: list[ShoppingLine] = [];
    for i in [root --> [?:Ingredient]] {
        key = jid(i);
        if key in need {
            lines.append(
                ShoppingLine(
                    ingredient_id=key,
                    name=i.name,
                    unit=i.unit,
                    qty=need[key],
                    cost=need[key] * i.price,
                    dishes=dishes.get(key, []),
                ),
            );
        }
    }
    lines = sorted(lines, key=lambda (x: ShoppingLine) -> str { x.name.lower() });
    return ShoppingList(lines=lines, total=sum([x.cost for x in lines]), meals=meals);
}
