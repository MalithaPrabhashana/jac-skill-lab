"""The shapes the server and the pages share: ingredients, recipes and plans as the pages see them."""

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str] = [],
        used_in: list[str] = [];
}

obj UseView {
    has kind: str,
        id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str] = [];
}

obj AllergenSource {
    has allergen: str,
        via_kind: str,
        via_id: str,
        via_name: str,
        path: list[str] = [];
}

obj RecipeRef {
    has id: str,
        name: str,
        direct: bool = True;
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str] = [],
        uses: int = 0;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str] = [],
        uses: list[UseView] = [],
        total_cost: float = 0.0,
        cost_per_serving: float = 0.0,
        allergens: list[str] = [],
        sources: list[AllergenSource] = [],
        used_in: list[RecipeRef] = [];
}

obj DraftLine {
    has kind: str,
        name: str,
        qty: float,
        unit: str,
        existing_id: str = "",
        price: float = 0.0,
        allergens: list[str] = [];
}

obj Draft {
    has name: str,
        servings: int,
        steps: list[str] = [],
        lines: list[DraftLine] = [];
}

obj Suggestion {
    has ingredient: str,
        substitute: str,
        reason: str,
        path: list[str] = [];
}

obj MealView {
    has id: str,
        day: int,
        servings: int,
        recipe_id: str,
        recipe_name: str,
        cost: float,
        allergens: list[str] = [];
}

obj ShoppingLine {
    has id: str,
        name: str,
        unit: str,
        qty: float,
        cost: float,
        got: bool = False;
}

obj ShoppingList {
    has lines: list[ShoppingLine] = [],
        total: float = 0.0,
        meals: int = 0;
}
