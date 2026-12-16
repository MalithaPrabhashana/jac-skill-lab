"""The shapes the server and the pages exchange: ingredients, recipes, plans and AI results."""

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_by: int = 0;
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int,
        used_in: int;
}

obj UseView {
    has id: str,
        kind: str,
        target_id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj AllergenSource {
    has via: str,
        ingredient: str,
        path: list[str];
}

obj AllergenInfo {
    has allergen: str,
        direct: bool,
        via: list[str],
        sources: list[AllergenSource];
}

obj UsedInView {
    has id: str,
        name: str,
        depth: int,
        path: list[str];
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseView],
        total_cost: float,
        cost_per_serving: float,
        allergens: list[AllergenInfo],
        used_in: list[UsedInView];
}

obj UseOption {
    has id: str,
        kind: str,
        name: str,
        unit: str;
}

obj DraftItem {
    has name: str,
        qty: float,
        unit: str,
        kind: str,
        match_id: str,
        price: float,
        allergens: list[str];
}

obj Draft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj ImportOutcome {
    has ok: bool,
        error: str,
        draft: Draft | None = None;
}

obj Substitute {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SubOutcome {
    has ok: bool,
        error: str,
        allergen: str,
        ingredients: list[str],
        items: list[Substitute];
}

obj PlanEntryView {
    has id: str,
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: int,
        cost: float,
        allergens: list[str];
}

obj ShoppingLine {
    has ingredient_id: str,
        name: str,
        unit: str,
        qty: float,
        price: float,
        cost: float,
        dishes: list[str];
}

obj ShoppingList {
    has lines: list[ShoppingLine],
        total: float,
        meals: int;
}
