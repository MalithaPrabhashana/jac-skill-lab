"""The values the server and the pages trade: ingredients, recipes, plans, shopping lists and AI drafts."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

glob UNITS: list[str] = ["g", "ml", "piece"];

glob DAYS: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

obj IngredientInfo {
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
        uses_count: int;
}

obj UseLine {
    has edge_id: str,
        kind: str,
        target_id: str,
        name: str,
        quantity: float,
        unit: str,
        cost: float;
}

obj AllergenSource {
    has allergen: str,
        via: str,
        ingredient: str,
        path: list[str];
}

obj UsedInEntry {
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
        uses: list[UseLine],
        cost_total: float,
        cost_per_serving: float,
        allergens: list[str],
        sources: list[AllergenSource],
        used_in: list[UsedInEntry];
}

obj DraftItem {
    has name: str,
        quantity: float,
        unit: str,
        existing_id: str,
        price: float,
        allergens: list[str];
}

obj RecipeDraft {
    has name: str = "",
        servings: int = 1,
        steps: list[str] = [],
        items: list[DraftItem] = [],
        error: str = "";
}

obj Suggestion {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SubstituteResult {
    has allergen: str = "",
        suggestions: list[Suggestion] = [],
        error: str = "";
}

obj PlanItem {
    has id: str,
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShoppingLine {
    has ingredient_id: str,
        name: str,
        unit: str,
        quantity: float,
        cost: float;
}

obj ShoppingList {
    has lines: list[ShoppingLine] = [],
        total: float = 0.0;
}
