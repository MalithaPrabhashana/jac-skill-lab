"""The shapes the pages and the server exchange: ingredients, recipes and their uses, plans, and AI drafts."""

glob UNITS: list[str] = ["g", "ml", "piece"];

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

obj IngredientInfo {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_in: list[str];
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int;
}

obj UseInfo {
    has kind: str,
        id: str,
        name: str,
        quantity: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj Carrier {
    has id: str,
        name: str,
        chains: list[str];
}

obj AllergenSource {
    has allergen: str,
        direct: list[str],
        via: list[Carrier];
}

obj UsedIn {
    has id: str,
        name: str,
        depth: int,
        chain: str;
}

obj Choice {
    has kind: str,
        id: str,
        name: str,
        unit: str;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseInfo],
        cost_total: float,
        cost_per_serving: float,
        allergens: list[AllergenSource],
        used_in: list[UsedIn],
        choices: list[Choice];
}

obj DraftItem {
    has kind: str,
        name: str,
        existing_id: str,
        quantity: float,
        unit: str,
        price: float,
        allergens: list[str],
        note: str;
}

obj DraftRecipe {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj Suggestion {
    has ingredient: str,
        found_in: str,
        substitute: str,
        reason: str;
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

obj Meal {
    has id: str,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj PlanDay {
    has day: int,
        name: str,
        meals: list[Meal];
}

obj ShoppingLine {
    has id: str,
        name: str,
        unit: str,
        quantity: float,
        price: float,
        cost: float,
        recipes: list[str];
}

obj WeekPlan {
    has days: list[PlanDay],
        shopping: list[ShoppingLine],
        total: float;
}
