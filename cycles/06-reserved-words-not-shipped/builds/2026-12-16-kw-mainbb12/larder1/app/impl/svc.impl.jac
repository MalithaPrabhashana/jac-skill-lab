impl check_ingredient(name: str, unit: str, price: float) -> str {
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the ingredient a name.");
    }
    if unit not in UNITS {
        raise RemoteRejected(detail="The unit must be g, ml or piece.");
    }
    if price < 0 {
        raise RemoteRejected(detail="The price can't be negative.");
    }
    return clean;
}

impl list_ingredients -> list[IngredientView] {
    items = [ingredient_view(i) for i in [root --> [?:Ingredient]]];
    return sorted(items, key=lambda (v: IngredientView) -> str { v.name.lower() });
}

impl add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientView {
    clean = check_ingredient(name, unit, price);
    for i in [root --> [?:Ingredient]] {
        if i.name.lower() == clean.lower() {
            raise RemoteRejected(detail=f"'{i.name}' is already in your larder.");
        }
    }
    i = root ++> Ingredient(
        name=clean, unit=unit, price=price, allergens=clean_allergens(allergens)
    );
    return ingredient_view(i);
}

impl update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView {
    i = my_ingredient(id);
    clean = check_ingredient(name, unit, price);
    for other in [root --> [?:Ingredient]] {
        if other is not i and other.name.lower() == clean.lower() {
            raise RemoteRejected(detail=f"'{other.name}' is already in your larder.");
        }
    }
    i.name = clean;
    i.unit = unit;
    i.price = price;
    i.allergens = clean_allergens(allergens);
    return ingredient_view(i);
}

impl delete_ingredient(id: str) -> bool {
    i = my_ingredient(id);
    users = [r.name for r in [i <-:UsesIngredient:<-]];
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{i.name} is used in {', '.join(users)}. Take it out of those recipes first."
        );
    }
    remove(i);
    return True;
}

impl check_recipe(name: str, servings: int) -> str {
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give the recipe a name.");
    }
    if servings < 1 {
        raise RemoteRejected(detail="A recipe makes at least 1 serving.");
    }
    return clean;
}

impl clean_steps(steps: list[str]) -> list[str] {
    return [s.strip() for s in steps if s.strip() != ""];
}

impl list_recipes -> list[RecipeSummary] {
    items = [recipe_summary(r) for r in [root --> [?:Recipe]]];
    return sorted(items, key=lambda (v: RecipeSummary) -> str { v.name.lower() });
}

impl create_recipe(name: str, servings: int, steps: list[str]) -> str {
    clean = check_recipe(name, servings);
    r = root ++> Recipe(name=clean, servings=servings, steps=clean_steps(steps));
    return jid(r);
}

impl get_recipe(id: str) -> RecipeDetail {
    return recipe_detail(my_recipe(id));
}

impl update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail {
    r = my_recipe(id);
    r.name = check_recipe(name, servings);
    r.servings = servings;
    r.steps = clean_steps(steps);
    return recipe_detail(r);
}

impl delete_recipe(id: str) -> bool {
    r = my_recipe(id);
    users = [p.name for p in [r <-:UsesRecipe:<-]];
    if len(users) > 0 {
        raise RemoteRejected(
            detail=f"{r.name} is used in {', '.join(users)}. Take it out of those recipes first."
        );
    }
    for p in [r <-:Planned:<-] {
        remove(p);
    }
    remove(r);
    return True;
}

impl add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail {
    r = my_recipe(recipe_id);
    if qty <= 0 {
        raise RemoteRejected(detail="The quantity must be more than 0.");
    }
    if kind == "ingredient" {
        i = my_ingredient(target_id);
        found = [edge r ->:UsesIngredient:-> i];
        if len(found) > 0 {
            found[0].qty = qty;
        } else {
            r +>:UsesIngredient(qty=qty):+> i;
        }
    } elif kind == "recipe" {
        sub = my_recipe(target_id);
        loop = loop_if_used(r, sub);
        if len(loop) > 0 {
            if sub is r {
                raise RemoteRejected(detail=f"{r.name} can't use itself.");
            }
            raise RemoteRejected(
                detail=f"{r.name} can't use {sub.name}: that would make {r.name} contain itself. "
                    f"The loop would be {' → '.join(loop)}.",
            );
        }
        links = [edge r ->:UsesRecipe:-> sub];
        if len(links) > 0 {
            links[0].qty = qty;
        } else {
            r +>:UsesRecipe(qty=qty):+> sub;
        }
    } else {
        raise RemoteRejected(detail="A recipe uses an ingredient or another recipe.");
    }
    return recipe_detail(r);
}

impl remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail {
    r = my_recipe(recipe_id);
    if kind == "ingredient" {
        i = my_ingredient(target_id);
        r del ->:UsesIngredient:-> i;
    } else {
        sub = my_recipe(target_id);
        r del ->:UsesRecipe:-> sub;
    }
    return recipe_detail(r);
}

impl draft_from_text(text: str) -> RecipeDraft {
    return read_draft(text);
}

impl save_draft(draft: RecipeDraft) -> str {
    name = check_recipe(draft.name, draft.servings);
    if len(draft.items) == 0 {
        raise RemoteRejected(detail="The recipe has nothing in it yet.");
    }
    for it in draft.items {
        if it.quantity <= 0 {
            raise RemoteRejected(detail=f"Give {it.name} a quantity more than 0.");
        }
        if it.kind == "new" and (it.name.strip() == "" or it.unit not in UNITS or it.price < 0) {
            raise RemoteRejected(
                detail=f"Check the name, unit and price of {it.name or 'a new ingredient'}."
            );
        }
    }
    r = root ++> Recipe(name=name, servings=draft.servings, steps=clean_steps(draft.steps));
    for it in draft.items {
        if it.kind == "recipe" {
            sub = my_recipe(it.match_id);
            links = [edge r ->:UsesRecipe:-> sub];
            if len(links) > 0 {
                links[0].qty = links[0].qty + it.quantity;
            } else {
                r +>:UsesRecipe(qty=it.quantity):+> sub;
            }
        } else {
            i: Ingredient | None = None;
            if it.kind == "existing" {
                i = my_ingredient(it.match_id);
            } else {
                same = [
                    x
                    for x in [root --> [?:Ingredient]]
                    if x.name.lower() == it.name.strip().lower()
                ];
                if len(same) > 0 {
                    i = same[0];
                } else {
                    i = root ++> Ingredient(
                        name=it.name.strip(),
                        unit=it.unit,
                        price=it.price,
                        allergens=clean_allergens(it.allergens),
                    );
                }
            }
            if i is not None {
                uses = [edge r ->:UsesIngredient:-> i];
                if len(uses) > 0 {
                    uses[0].qty = uses[0].qty + it.quantity;
                } else {
                    r +>:UsesIngredient(qty=it.quantity):+> i;
                }
            }
        }
    }
    return jid(r);
}

impl suggest_substitutes(recipe_id: str, allergen: str) -> list[Substitute] {
    return swaps_for(my_recipe(recipe_id), allergen);
}

impl list_plan -> list[PlanItem] {
    return plan_items();
}

impl plan_recipe(day: str, recipe_id: str, servings: int) -> list[PlanItem] {
    if day not in DAYS {
        raise RemoteRejected(detail="Pick a day of the week.");
    }
    if servings < 1 {
        raise RemoteRejected(detail="Plan at least 1 serving.");
    }
    r = my_recipe(recipe_id);
    p = root ++> PlanEntry(day=day, servings=servings);
    p +>:Planned:+> r;
    return plan_items();
}

impl set_plan_servings(id: str, servings: int) -> list[PlanItem] {
    if servings < 1 {
        raise RemoteRejected(detail="Plan at least 1 serving.");
    }
    p = my_plan_entry(id);
    p.servings = servings;
    return plan_items();
}

impl unplan(id: str) -> list[PlanItem] {
    remove(my_plan_entry(id));
    return plan_items();
}

impl clear_plan -> list[PlanItem] {
    for p in [root --> [?:PlanEntry]] {
        remove(p);
    }
    return plan_items();
}

impl shopping_list -> ShoppingList {
    return shopping();
}
