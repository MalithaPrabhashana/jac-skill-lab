"""The types the server and the pages share: the fixed lists, and each view of the larder a page is sent."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

glob UNITS: list[str] = ["g", "ml", "piece"];

obj IngredientInfo {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str] = [],
        used_in: list[str] = [];
}

obj RecipeCard {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str] = [],
        uses: int = 0,
        used_in: int = 0;
}

obj UseLine {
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
        brought_by: list[str] = [],
        paths: list[list[str]] = [];
}

obj UsedInLine {
    has id: str,
        name: str,
        direct: bool,
        via: str = "";
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str] = [],
        uses: list[UseLine] = [],
        total_cost: float = 0.0,
        cost_per_serving: float = 0.0,
        allergens: list[AllergenSource] = [],
        used_in: list[UsedInLine] = [];
}

obj DraftItem {
    has kind: str,
        name: str,
        qty: float,
        unit: str,
        match_id: str = "",
        price: float = 0.0,
        allergens: list[str] = [];
}

obj RecipeDraft {
    has name: str,
        servings: int,
        steps: list[str] = [],
        items: list[DraftItem] = [];
}

obj Substitute {
    has ingredient: str,
        substitute: str,
        reason: str,
        via: str = "";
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

obj PlanEntry {
    has id: str,
        day: int,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShoppingLine {
    has id: str,
        name: str,
        unit: str,
        qty: float,
        price: float,
        cost: float,
        dishes: list[str] = [];
}

obj ShoppingList {
    has lines: list[ShoppingLine] = [],
        total: float = 0.0,
        meals: int = 0;
}
