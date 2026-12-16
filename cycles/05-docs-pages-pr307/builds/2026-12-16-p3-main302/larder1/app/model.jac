"""What crosses between the server and the pages: ingredients, recipes, plans and AI answers as plain records."""

glob UNITS: list[str] = ["g", "ml", "piece"],
     ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     DAYS: list[str] = [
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
        allergens: list[str] = [],
        used_in: int = 0;
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str] = [],
        uses: int = 0;
}

obj UseLine {
    has kind: str,
        id: str,
        name: str,
        quantity: float,
        unit: str,
        cost: float,
        allergens: list[str] = [];
}

obj AllergenSource {
    has ingredient: str,
        via: str = "",
        via_id: str = "",
        path: list[str] = [];
}

obj AllergenInfo {
    has allergen: str,
        sources: list[AllergenSource] = [];
}

obj UsedIn {
    has id: str,
        name: str,
        depth: int,
        path: list[str] = [];
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str] = [],
        uses: list[UseLine] = [],
        total_cost: float = 0.0,
        cost_per_serving: float = 0.0,
        allergens: list[AllergenInfo] = [],
        used_in: list[UsedIn] = [];
}

obj DraftItem {
    has kind: str = "ingredient",
        name: str = "",
        quantity: float = 0.0,
        unit: str = "g",
        existing_id: str = "",
        price: float = 0.0,
        allergens: list[str] = [],
        note: str = "";
}

obj Draft {
    has name: str = "",
        servings: int = 1,
        steps: list[str] = [],
        items: list[DraftItem] = [],
        error: str = "";
}

obj Substitute {
    has ingredient: str,
        substitute: str,
        reason: str,
        where: str = "";
}

obj SubstituteAnswer {
    has allergen: str,
        suggestions: list[Substitute] = [],
        error: str = "";
}

obj PlanEntry {
    has id: str,
        day: int,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj WeekPlan {
    has entries: list[PlanEntry] = [],
        total_cost: float = 0.0;
}

obj ShoppingLine {
    has ingredient_id: str,
        name: str,
        unit: str,
        quantity: float,
        cost: float,
        dishes: list[str] = [];
}

obj ShoppingList {
    has lines: list[ShoppingLine] = [],
        total_cost: float = 0.0,
        meals: int = 0;
}
