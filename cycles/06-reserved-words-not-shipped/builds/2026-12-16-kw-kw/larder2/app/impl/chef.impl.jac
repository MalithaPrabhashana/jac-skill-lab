impl to_draft(read: ReadRecipe, larder: list[IngredientInfo], recipes: list[RecipeCard]) -> Draft {
    items: list[DraftItem] = [];
    for line in read.items {
        qty = line.quantity if line.quantity > 0 else 1.0;
        made: DraftItem | None = None;
        if line.recipe_match.strip() != "" {
            for c in recipes {
                if same_name(c.name, line.recipe_match) {
                    made = DraftItem(
                        kind="recipe",
                        ref_id=c.id,
                        name=c.name,
                        quantity=qty,
                        unit="servings",
                        allergens=c.allergens,
                        note=line.note,
                    );
                }
            }
        }
        if made is None {
            for i in larder {
                if same_name(i.name, line.larder_match) or same_name(i.name, line.name) {
                    made = DraftItem(
                        kind="ingredient",
                        ref_id=i.id,
                        name=i.name,
                        quantity=qty,
                        unit=i.unit,
                        allergens=i.allergens,
                        price=i.price,
                        note=line.note,
                    );
                }
            }
        }
        if made is None {
            made = DraftItem(
                kind="new",
                name=tidy(line.name) if tidy(line.name) != "" else "Ingredient",
                quantity=qty,
                unit=line.unit if line.unit in UNITS else "g",
                allergens=sorted_allergens([a.lower() for a in line.allergens]),
                note=line.note,
            );
        }
        merged = False;
        for (n, prev) in enumerate(items) {
            if prev.kind == made.kind and same_name(prev.name, made.name) {
                items[n] = DraftItem(
                    kind=prev.kind,
                    ref_id=prev.ref_id,
                    name=prev.name,
                    quantity=prev.quantity + made.quantity,
                    unit=prev.unit,
                    allergens=prev.allergens,
                    price=prev.price,
                    note=prev.note,
                );
                merged = True;
            }
        }
        if not merged {
            items.append(made);
        }
    }
    title = tidy(read.name);
    return Draft(
        name=title if title != "" else "Imported recipe",
        servings=min(max(read.servings, 1), 1000),
        steps=clean_steps(read.steps),
        items=items,
    );
}

impl culprits_of(paths: list[list[str]], dish: str) -> list[Culprit] {
    found: list[Culprit] = [];
    seen: set[str] = set();
    for p in paths {
        if len(p) == 0 {
            continue;
        }
        ingredient = p[-1];
        holder = p[-2] if len(p) > 1 else dish;
        key = ingredient.lower() + "|" + holder.lower();
        if key not in seen {
            seen.add(key);
            found.append(Culprit(ingredient=ingredient, in_recipe=holder));
        }
    }
    return found;
}
