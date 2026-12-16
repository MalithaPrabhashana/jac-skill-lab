impl my_ingredients -> list[Ingredient] {
    return sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
}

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
        if i.name.strip().lower() == wanted {
            return i;
        }
    }
    return None;
}

impl ingredient_problem(name: str, unit: str, price: float, allergens: list[str]) -> str {
    if name.strip() == "" {
        return "Give the ingredient a name.";
    }
    if unit not in UNITS {
        return f"The unit must be one of {', '.join(UNITS)}.";
    }
    if price < 0.0 {
        return "The price can't be negative.";
    }
    for a in allergens {
        if a not in ALLERGENS {
            return f"'{a}' is not an allergen Larder knows: {', '.join(ALLERGENS)}.";
        }
    }
    return "";
}

impl clean_allergens(allergens: list[str]) -> list[str] {
    return [a for a in ALLERGENS if a in allergens];
}

impl ingredient_info(i: Ingredient) -> IngredientInfo {
    return IngredientInfo(
        id=jid(i),
        name=i.name,
        unit=i.unit,
        price=i.price,
        allergens=list(i.allergens),
        used_by=len([i <-:UsesIngredient:<-]),
    );
}

impl FindUsers.climb with Recipe entry {
    key = jid(here);
    if key in self.seen {
        return;
    }
    if len(self.seen) > 0 {
        report here;
    }
    self.seen.add(key);
    visit [<-:UsesRecipe:<-];
}

impl my_recipes -> list[Recipe] {
    return sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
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
        if r.name.strip().lower() == wanted {
            return r;
        }
    }
    return None;
}

impl recipe_problem(name: str, servings: int) -> str {
    if name.strip() == "" {
        return "Give the recipe a name.";
    }
    if servings < 1 {
        return "A recipe makes at least 1 serving.";
    }
    return "";
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl batch_cost(r: Recipe) -> float {
    total = 0.0;
    for e in [edge r ->:UsesIngredient:->] {
        total += e.qty * [e -->][0].price;
    }
    for link in [edge r ->:UsesRecipe:->] {
        used = [link -->][0];
        total += link.servings / used.servings * batch_cost(used);
    }
    return total;
}

impl path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe] {
    if start is goal {
        return [start];
    }
    seen.add(jid(start));
    for nxt in [start ->:UsesRecipe:->] {
        if jid(nxt) not in seen {
            rest = path_between(nxt, goal, seen);
            if len(rest) > 0 {
                return [start] + rest;
            }
        }
    }
    return [];
}

impl loop_if_used(r: Recipe, used: Recipe) -> list[str] {
    path = path_between(used, r, set());
    if len(path) == 0 {
        return [];
    }
    return [r.name] + [p.name for p in path];
}

impl gather_allergens(r: Recipe, via: list[str], found: dict[str, list[AllergenSource]]) {
    for i in [r ->:UsesIngredient:->] {
        for a in i.allergens {
            found[a] = found.get(a, []) + [AllergenSource(ingredient=i.name, via=via)];
        }
    }
    for used in [r ->:UsesRecipe:->] {
        gather_allergens(used, via + [used.name], found);
    }
}

impl allergen_trails(r: Recipe) -> list[AllergenTrail] {
    found: dict[str, list[AllergenSource]] = {};
    gather_allergens(r, [], found);
    trails: list[AllergenTrail] = [];
    for a in ALLERGENS {
        if a in found {
            brought: list[str] = [];
            for src in found[a] {
                first = src.via[0] if len(src.via) > 0 else "";
                if first not in brought {
                    brought.append(first);
                }
            }
            trails.append(AllergenTrail(allergen=a, brought_by=brought, sources=found[a]));
        }
    }
    return trails;
}

impl allergens_of(r: Recipe) -> list[str] {
    found: dict[str, list[AllergenSource]] = {};
    gather_allergens(r, [], found);
    return [a for a in ALLERGENS if a in found];
}

impl users_of(r: Recipe) -> list[UsedIn] {
    direct = [jid(u) for u in [r <-:UsesRecipe:<-]];
    walk = r spawn FindUsers();
    found = [UsedIn(id=jid(u), name=u.name, direct=jid(u) in direct) for u in walk.reports];
    return sorted(
        found, key=lambda (u: UsedIn) -> str { ("0" if u.direct else "1") + u.name.lower() }
    );
}

impl use_lines(r: Recipe) -> list[UseLine] {
    lines: list[UseLine] = [];
    for e in [edge r ->:UsesIngredient:->] {
        i = [e -->][0];
        lines.append(
            UseLine(
                id=jid(e),
                kind="ingredient",
                target_id=jid(i),
                name=i.name,
                qty=e.qty,
                unit=i.unit,
                cost=e.qty * i.price,
            ),
        );
    }
    for link in [edge r ->:UsesRecipe:->] {
        used = [link -->][0];
        lines.append(
            UseLine(
                id=jid(link),
                kind="recipe",
                target_id=jid(used),
                name=used.name,
                qty=link.servings,
                unit="serving" if link.servings == 1.0 else "servings",
                cost=link.servings / used.servings * batch_cost(used),
            ),
        );
    }
    return lines;
}

impl recipe_card(r: Recipe) -> RecipeCard {
    return RecipeCard(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        cost_per_serving=batch_cost(r) / r.servings,
        allergens=allergens_of(r),
        uses=len([edge r -->]),
    );
}

impl recipe_detail(r: Recipe) -> RecipeDetail {
    total = batch_cost(r);
    return RecipeDetail(
        id=jid(r),
        name=r.name,
        servings=r.servings,
        steps=list(r.steps),
        uses=use_lines(r),
        total_cost=total,
        cost_per_serving=total / r.servings,
        allergens=allergen_trails(r),
        used_in=users_of(r),
    );
}

impl amount_text(x: float) -> str {
    text = f"{x:.2f}".rstrip("0").rstrip(".");
    return text if text != "" else "0";
}

impl my_week -> Week {
    found = [root --> [?:Week]];
    if len(found) > 0 {
        return found[0];
    }
    return root ++> Week();
}

impl plan_entries(week: Week) -> list[PlanEntry] {
    entries: list[PlanEntry] = [];
    for p in [edge week ->:Planned:->] {
        r = [p -->][0];
        entries.append(
            PlanEntry(
                id=jid(p),
                day=p.day,
                recipe_id=jid(r),
                recipe_name=r.name,
                servings=p.servings,
                cost=p.servings / r.servings * batch_cost(r),
            ),
        );
    }
    return sorted(
        entries, key=lambda (e: PlanEntry) -> int { DAYS.index(e.day) if e.day in DAYS else 7 }
    );
}

impl gather_needs(
    r: Recipe, factor: float, amounts: dict[str, float], found: dict[str, Ingredient]
) {
    for e in [edge r ->:UsesIngredient:->] {
        i = [e -->][0];
        key = jid(i);
        amounts[key] = amounts.get(key, 0.0) + e.qty * factor;
        found[key] = i;
    }
    for link in [edge r ->:UsesRecipe:->] {
        used = [link -->][0];
        gather_needs(used, factor * link.servings / used.servings, amounts, found);
    }
}

impl shopping_for(week: Week) -> ShoppingList {
    amounts: dict[str, float] = {};
    found: dict[str, Ingredient] = {};
    meals = 0;
    for p in [edge week ->:Planned:->] {
        r = [p -->][0];
        gather_needs(r, p.servings / r.servings, amounts, found);
        meals += 1;
    }
    lines = [
        ShoppingLine(
            id=key,
            name=found[key].name,
            unit=found[key].unit,
            qty=amounts[key],
            price=found[key].price,
            cost=amounts[key] * found[key].price,
            allergens=list(found[key].allergens),
        )
        for key in amounts
    ];
    lines = sorted(lines, key=lambda (l: ShoppingLine) -> str { l.name.lower() });
    return ShoppingList(lines=lines, total=sum([l.cost for l in lines]), meals=meals);
}
