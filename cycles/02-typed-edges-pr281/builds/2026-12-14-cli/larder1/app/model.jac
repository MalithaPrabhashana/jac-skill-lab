"""The shapes the server and the pages share: ingredients, recipes, the week and the shopping list as views."""

obj Outcome {
    has ok: bool,
        error: str = "",
        id: str = "";
}

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_in: list[str] = [];
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int,
        used_by: int;
}

obj UseView {
    has id: str,
        kind: str,
        target_id: str,
        name: str,
        quantity: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj AllergenSource {
    has allergen: str,
        direct: list[str],
        via: list[str],
        paths: list[str];
}

obj UsedInView {
    has id: str,
        name: str,
        direct: bool,
        path: str;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseView],
        total_cost: float,
        cost_per_serving: float,
        allergens: list[AllergenSource],
        used_in: list[UsedInView];
}

obj DraftItem {
    has name: str,
        quantity: float,
        unit: str,
        kind: str,
        target_id: str = "",
        price: float = 0.0,
        allergens: list[str] = [],
        source: str = "";
}

obj RecipeDraft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj DraftResult {
    has ok: bool,
        error: str = "",
        draft: RecipeDraft | None = None;
}

obj Suggestion {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SubstituteResult {
    has ok: bool,
        error: str = "",
        allergen: str = "",
        ingredients: list[str] = [],
        suggestions: list[Suggestion] = [];
}

obj MealView {
    has id: str,
        day: int,
        recipe_id: str,
        recipe_name: str,
        servings: int,
        cost: float,
        allergens: list[str];
}

obj ShoppingLine {
    has id: str,
        name: str,
        unit: str,
        quantity: float,
        cost: float,
        dishes: list[str];
}

obj ShoppingList {
    has lines: list[ShoppingLine],
        total: float,
        meals: int;
}
