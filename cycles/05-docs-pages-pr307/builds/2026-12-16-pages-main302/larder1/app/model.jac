"""The values the server and the pages trade: ingredients, recipes, drafts, the week plan and the shopping list."""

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

obj Outcome {
    has ok: bool = True,
        error: str = "",
        id: str = "";
}

obj IngredientInput {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str];
}

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_in: int = 0;
}

obj RecipeInput {
    has name: str,
        servings: int,
        steps: list[str];
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int = 0,
        used_by: int = 0;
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

obj AllergenSource {
    has kind: str,
        id: str,
        name: str,
        path: list[str],
        ingredients: list[str];
}

obj AllergenTrace {
    has allergen: str,
        sources: list[AllergenSource];
}

obj UsedInView {
    has id: str,
        name: str,
        depth: int,
        via: str;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseView],
        total_cost: float,
        cost_per_serving: float,
        allergens: list[AllergenTrace],
        used_in: list[UsedInView];
}

obj Choice {
    has kind: str,
        id: str,
        name: str,
        unit: str;
}

obj DraftLine {
    has name: str,
        qty: float,
        unit: str,
        kind: str = "ingredient",
        match_id: str = "",
        price: float = 0.0,
        allergens: list[str] = [];
}

obj RecipeDraft {
    has name: str,
        servings: int,
        steps: list[str],
        lines: list[DraftLine];
}

obj DraftResult {
    has ok: bool = True,
        error: str = "",
        draft: RecipeDraft | None = None;
}

obj Substitute {
    has ingredient: str,
        through: str,
        suggestion: str,
        reason: str;
}

obj SubstituteResult {
    has ok: bool = True,
        error: str = "",
        allergen: str = "",
        suggestions: list[Substitute] = [];
}

obj PlanItem {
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
        cost: float,
        recipes: list[str];
}

obj ShoppingList {
    has lines: list[ShoppingLine],
        total: float,
        meals: int;
}
