"""The values the server and the pages trade: ingredients, recipes, the week's plan and what the AI drafts."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

glob UNITS: list[str] = ["g", "ml", "piece"];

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
        used_by: list[str] = [];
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
    has target_id: str,
        kind: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj AllergenSource {
    has allergen: str,
        paths: list[str],
        via: list[str],
        direct: bool;
}

obj RecipeRef {
    has id: str,
        name: str,
        direct: bool;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseView],
        cost_total: float,
        cost_per_serving: float,
        allergens: list[AllergenSource],
        used_in: list[RecipeRef];
}

obj DraftItem {
    has name: str,
        quantity: float,
        unit: str,
        ingredient_id: str = "",
        price: float = 0.0,
        allergens: list[str] = [];
}

obj Draft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj DraftReply {
    has ok: bool,
        error: str = "",
        draft: Draft | None = None;
}

obj Suggestion {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SuggestionReply {
    has ok: bool,
        error: str = "",
        allergen: str = "",
        sources: list[str] = [],
        items: list[Suggestion] = [];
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

obj SlotView {
    has id: str,
        day: int,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShopLine {
    has ingredient_id: str,
        name: str,
        unit: str,
        quantity: float,
        cost: float,
        recipes: list[str];
}

obj ShoppingList {
    has lines: list[ShopLine],
        total: float,
        meals: int;
}
