"""What the server and the pages both name: the larder's units and allergens, and the views of its things."""

glob UNITS: list[str] = ["g", "ml", "piece"];

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_by: list[str] = [];
}

obj Outcome {
    has ok: bool,
        error: str = "",
        id: str = "";
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int;
}

obj UseView {
    has id: str,
        kind: str,
        target: str,
        name: str,
        quantity: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj AllergenSource {
    has allergen: str,
        via: list[str],
        paths: list[str];
}

obj UsedInView {
    has id: str,
        name: str,
        direct: bool,
        through: str = "";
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
        kind: str = "ingredient",
        existing_id: str = "",
        quantity: float = 0.0,
        unit: str = "g",
        price: float = 0.0,
        allergens: list[str] = [];
}

obj Draft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj DraftResult {
    has ok: bool,
        error: str = "",
        draft: Draft | None = None;
}

obj Suggestion {
    has replaces: str,
        substitute: str,
        reason: str;
}

obj SuggestionResult {
    has ok: bool,
        error: str = "",
        suggestions: list[Suggestion] = [];
}

glob DAYS: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

obj MealView {
    has id: str,
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShoppingItem {
    has id: str,
        name: str,
        unit: str,
        quantity: float,
        cost: float,
        recipes: list[str],
        got: bool = False;
}

obj ShoppingList {
    has items: list[ShoppingItem],
        total: float,
        meals: int;
}
