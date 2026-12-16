impl own_ingredient(id: str) -> Ingredient {
    for i in [root --> [?:Ingredient]] {
        if jid(i) == id {
            return i;
        }
    }
    raise RemoteRejected(detail="That ingredient isn't in your larder.");
}

impl ingredient_named(name: str) -> Ingredient | None {
    wanted = name.strip().lower();
    for i in [root --> [?:Ingredient]] {
        if i.name.lower() == wanted {
            return i;
        }
    }
    return None;
}

impl list_ingredients -> list[IngredientView] {
    found = sorted([root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() });
    return [ingredient_view(i) for i in found];
}

impl save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView {
    called = name.strip();
    if called == "" {
        raise RemoteRejected(detail="Give the ingredient a name.");
    }
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit must be g, ml or piece.");
    }
    if price < 0 {
        raise RemoteRejected(detail="The price can't be negative.");
    }
    same = ingredient_named(called);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"Your larder already has {same.name}.");
    }
    if id == "" {
        made = root ++> Ingredient(
            name=called, unit=unit, price=price, allergens=clean_allergens(allergens)
        );
        return ingredient_view(made);
    }
    i = own_ingredient(id);
    i.name = called;
    i.unit = unit;
    i.price = price;
    i.allergens = clean_allergens(allergens);
    return ingredient_view(i);
}

impl delete_ingredient(id: str) {
    i = own_ingredient(id);
    users = sorted([r.name for r in [i <-:UsesIngredient:<-]]);
    if users {
        raise RemoteRejected(
            detail=f"{i.name} is used by {', '.join(users)}. Remove it from those recipes first."
        );
    }
    del i;
}

impl own_recipe(id: str) -> Recipe {
    for r in [root --> [?:Recipe]] {
        if jid(r) == id {
            return r;
        }
    }
    raise RemoteRejected(detail="That recipe isn't one of yours.");
}

impl recipe_named(name: str) -> Recipe | None {
    wanted = name.strip().lower();
    for r in [root --> [?:Recipe]] {
        if r.name.lower() == wanted {
            return r;
        }
    }
    return None;
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl check_recipe_fields(id: str, name: str, servings: int) -> str {
    called = name.strip();
    if called == "" {
        raise RemoteRejected(detail="Give the recipe a name.");
    }
    if servings < 1 {
        raise RemoteRejected(detail="A recipe makes at least 1 serving.");
    }
    same = recipe_named(called);
    if same is not None and jid(same) != id {
        raise RemoteRejected(detail=f"You already have a recipe called {same.name}.");
    }
    return called;
}

impl list_recipes -> list[RecipeSummary] {
    found = sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() });
    return [recipe_summary(r) for r in found];
}

impl get_recipe(id: str) -> RecipeDetail {
    return recipe_detail(own_recipe(id));
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> str {
    called = check_recipe_fields("", name, servings);
    made = root ++> Recipe(name=called, servings=servings, steps=clean_steps(steps));
    return jid(made);
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = own_recipe(id);
    called = check_recipe_fields(id, name, servings);
    r.name = called;
    r.servings = servings;
    r.steps = clean_steps(steps);
    return recipe_detail(r);
}

impl delete_recipe(id: str) {
    r = own_recipe(id);
    users = sorted([u.name for u in [r <-:UsesRecipe:<-]]);
    if users {
        raise RemoteRejected(
            detail=f"{r.name} is used by {', '.join(users)}. Remove it from those recipes first."
        );
    }
    del r;
}

impl recipe_choices(id: str) -> list[Choice] {
    me = own_recipe(id);
    picks: list[Choice] = [];
    for i in sorted(
        [root --> [?:Ingredient]], key=lambda (i: Ingredient) -> str { i.name.lower() }
    ) {
        picks.append(Choice(id=jid(i), name=i.name, kind="ingredient", unit=i.unit));
    }
    for r in sorted([root --> [?:Recipe]], key=lambda (r: Recipe) -> str { r.name.lower() }) {
        if r != me {
            picks.append(Choice(id=jid(r), name=r.name, kind="recipe", unit="servings"));
        }
    }
    return picks;
}

impl set_use(recipe_id: str, target_id: str, quantity: float) -> RecipeDetail {
    r = own_recipe(recipe_id);
    if quantity <= 0 {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    for i in [root --> [?:Ingredient]] {
        if jid(i) == target_id {
            found = [edge r ->:UsesIngredient:-> i];
            if found {
                found[0].quantity = quantity;
            } else {
                r +>:UsesIngredient(quantity=quantity):+> i;
            }
            return recipe_detail(r);
        }
    }
    sub = own_recipe(target_id);
    if sub == r {
        raise RemoteRejected(detail=f"{r.name} can't use itself.");
    }
    loop = loop_through(r, sub);
    if loop {
        raise RemoteRejected(
            detail=f"{r.name} can't use {sub.name}: that would make a loop ({' → '.join(loop)})."
        );
    }
    linked = [edge r ->:UsesRecipe:-> sub];
    if linked {
        linked[0].servings = quantity;
    } else {
        r +>:UsesRecipe(servings=quantity):+> sub;
    }
    return recipe_detail(r);
}

impl remove_use(recipe_id: str, target_id: str) -> RecipeDetail {
    r = own_recipe(recipe_id);
    for i in [r ->:UsesIngredient:->] {
        if jid(i) == target_id {
            r del ->:UsesIngredient:-> i;
        }
    }
    for sub in [r ->:UsesRecipe:->] {
        if jid(sub) == target_id {
            r del ->:UsesRecipe:-> sub;
        }
    }
    return recipe_detail(r);
}

impl ai_trouble(e: Exception) -> str {
    said = str(e);
    if "OPENAI_API_KEY" in said or "401" in said {
        return "The AI service isn't set up on this server (no valid API key).";
    }
    if "timed out" in said or "timeout" in said.lower() {
        return "The AI took too long to answer.";
    }
    if "doesn't fit" in said {
        return "The AI's answer didn't make sense.";
    }
    return "The AI couldn't answer just now.";
}

impl draft_recipe(text: str) -> DraftReply {
    pasted = text.strip();
    if pasted == "" {
        return DraftReply(error="Paste a recipe first.");
    }
    if len(pasted) > 20000 {
        return DraftReply(error="That's too long: paste one recipe at a time.");
    }
    larder = [root --> [?:Ingredient]];
    try {
        read = read_recipe(pasted, [f"{i.name} ({i.unit})" for i in larder]);
    } except ByError as e {
        print("draft_recipe:", e);
        return DraftReply(error=ai_trouble(e));
    }
    items: list[DraftItem] = [];
    for it in read.items {
        if it.name.strip() == "" or it.quantity <= 0 {
            continue;
        }
        known = ingredient_named(it.name);
        if known is not None {
            items.append(
                DraftItem(
                    name=known.name,
                    quantity=it.quantity,
                    unit=known.unit,
                    ingredient_id=jid(known),
                    price=known.price,
                    allergens=list(known.allergens),
                ),
            );
        } else {
            items.append(
                DraftItem(
                    name=it.name.strip(),
                    quantity=it.quantity,
                    unit=it.unit if it.unit in UNITS else "g",
                    price=max(it.price_per_unit, 0.0),
                    allergens=clean_allergens(it.allergens),
                ),
            );
        }
    }
    if not items and not read.steps {
        return DraftReply(error="The AI couldn't find a recipe in that text.");
    }
    return DraftReply(
        draft=Draft(
            name=read.name.strip() or "Imported recipe",
            servings=max(read.servings, 1),
            steps=clean_steps(read.steps),
            items=items,
        ),
    );
}

impl save_draft(draft: Draft) -> str {
    called = check_recipe_fields("", draft.name, draft.servings);
    wanted: list[tuple[Ingredient | None, DraftItem]] = [];
    for it in draft.items {
        if it.quantity <= 0 {
            raise RemoteRejected(
                detail=f"{it.name or 'An ingredient'} needs a quantity of more than 0."
            );
        }
        if it.ingredient_id != "" {
            wanted.append((own_ingredient(it.ingredient_id), it));
        } else {
            if it.name.strip() == "" {
                raise RemoteRejected(detail="Every ingredient needs a name.");
            }
            if it.unit not in UNITS {
                raise RemoteRejected(detail=f"{it.name}: the unit must be g, ml or piece.");
            }
            if it.price < 0 {
                raise RemoteRejected(detail=f"{it.name}: the price can't be negative.");
            }
            wanted.append((ingredient_named(it.name), it));
        }
    }
    made = root ++> Recipe(name=called, servings=draft.servings, steps=clean_steps(draft.steps));
    for (have, it) in wanted {
        i: Ingredient | None = have;
        if i is None {
            i = root ++> Ingredient(
                name=it.name.strip(),
                unit=it.unit,
                price=it.price,
                allergens=clean_allergens(it.allergens),
            );
        }
        linked = [edge made ->:UsesIngredient:-> i];
        if linked {
            linked[0].quantity = linked[0].quantity + it.quantity;
        } else {
            made +>:UsesIngredient(quantity=it.quantity):+> i;
        }
    }
    return jid(made);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteReply {
    r = own_recipe(recipe_id);
    if allergen not in ALLERGENS {
        return SubstituteReply(allergen=allergen, error="Pick one of the six allergens.");
    }
    found = [v for v in allergens_of(r) if v.allergen == allergen];
    if not found {
        return SubstituteReply(allergen=allergen, error=f"{r.name} doesn't contain {allergen}.");
    }
    sources = found[0].sources;
    names = [
        (p.ingredient + (" (in " + " › ".join(p.via) + ")" if p.via else ""))
        for p in sources
    ];
    try {
        got = suggest_substitutes_for(r.name, allergen, names, list(r.steps));
    } except ByError as e {
        print("suggest_substitutes:", e);
        return SubstituteReply(allergen=allergen, error=ai_trouble(e));
    }
    views: list[SubstituteView] = [];
    for p in sources {
        for s in got.items {
            said = s.ingredient.lower();
            if said == p.ingredient.lower() or said.startswith(p.ingredient.lower() + " ") {
                views.append(
                    SubstituteView(
                        ingredient=p.ingredient, via=p.via, substitute=s.substitute, reason=s.reason
                    ),
                );
                break;
            }
        }
    }
    if not views {
        for s in got.items {
            views.append(
                SubstituteView(
                    ingredient=s.ingredient, via=[], substitute=s.substitute, reason=s.reason
                ),
            );
        }
    }
    if not views {
        return SubstituteReply(
            allergen=allergen, error="The AI didn't suggest anything. Try again."
        );
    }
    return SubstituteReply(allergen=allergen, items=views);
}

impl week_days -> list[Day] {
    have = [root --> [?:Day]];
    days: list[Day] = [];
    for name in DAYS {
        same = [d for d in have if d.name == name];
        if same {
            days.append(same[0]);
        } else {
            days.append(root ++> Day(name=name));
        }
    }
    return days;
}

impl week_view -> WeekView {
    views: list[DayView] = [];
    total = 0.0;
    for d in week_days() {
        entries: list[PlanEntryView] = [];
        for p in [edge d ->:Plans:->] {
            r: Recipe = [p -->][0];
            cost = p.servings * serving_cost(r);
            total += cost;
            entries.append(
                PlanEntryView(recipe_id=jid(r), name=r.name, servings=p.servings, cost=cost)
            );
        }
        views.append(DayView(day=d.name, entries=entries));
    }
    return WeekView(days=views, total=total);
}

impl get_week -> WeekView {
    return week_view();
}

impl plan_recipe(day: str, recipe_id: str, servings: float) -> WeekView {
    if day not in DAYS {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    if servings <= 0 {
        raise RemoteRejected(detail="Plan at least some servings.");
    }
    r = own_recipe(recipe_id);
    d = [x for x in week_days() if x.name == day][0];
    linked = [edge d ->:Plans:-> r];
    if linked {
        linked[0].servings = servings;
    } else {
        d +>:Plans(servings=servings):+> r;
    }
    return week_view();
}

impl unplan_recipe(day: str, recipe_id: str) -> WeekView {
    for d in week_days() {
        if d.name == day {
            for r in [d ->:Plans:->] {
                if jid(r) == recipe_id {
                    d del ->:Plans:-> r;
                }
            }
        }
    }
    return week_view();
}

impl clear_week -> WeekView {
    for d in week_days() {
        for r in [d ->:Plans:->] {
            d del ->:Plans:-> r;
        }
    }
    return week_view();
}

impl shopping_list -> ShoppingList {
    plans: list[tuple[Recipe, float]] = [];
    for d in week_days() {
        for p in [edge d ->:Plans:->] {
            r: Recipe = [p -->][0];
            plans.append((r, p.servings));
        }
    }
    return shopping_for(plans);
}
