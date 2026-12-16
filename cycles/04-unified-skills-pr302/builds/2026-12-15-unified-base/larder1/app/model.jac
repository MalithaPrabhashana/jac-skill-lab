"""The values the server and the pages share: units, allergens and the views of ingredients, recipes and plans."""

glob UNITS: list[str] = ["g", "ml", "piece"];

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

glob DAYS: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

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
    has kind: str,
        id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj AllergenView {
    has name: str,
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
        allergens: list[AllergenView],
        used_in: list[UsedInView];
}

obj DraftItem {
    has name: str,
        qty: float,
        unit: str,
        match_id: str,
        price: float,
        allergens: list[str];
}

obj RecipeDraft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem],
        error: str = "";
}

obj Suggestion {
    has ingredient: str,
        via: str,
        substitute: str,
        reason: str;
}

obj SubstituteResult {
    has allergen: str,
        suggestions: list[Suggestion],
        error: str = "";
}

obj PlanView {
    has id: str,
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: int,
        cost: float;
}

obj ShopItem {
    has id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        recipes: list[str];
}

obj ShoppingList {
    has items: list[ShopItem],
        total: float,
        meals: int;
}
