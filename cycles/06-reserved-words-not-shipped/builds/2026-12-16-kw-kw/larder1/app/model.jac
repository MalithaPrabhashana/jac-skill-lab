"""The values Larder's server and pages pass each other, and the fixed lists of units and allergens."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

glob UNITS: list[str] = ["g", "ml", "piece"];

obj IngredientForm {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [],
        id: str = "";
}

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str] = [],
        used_in: list[str] = [];
}

obj RecipeRef {
    has id: str,
        name: str,
        direct: bool = True;
}

obj RecipeForm {
    has name: str,
        servings: int,
        steps: list[str] = [],
        id: str = "";
}

obj RecipeCard {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str] = [],
        uses: int = 0;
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
    has ingredient: str,
        path: list[str] = [];
}

obj AllergenView {
    has allergen: str,
        sources: list[AllergenSource] = [];
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str] = [],
        uses: list[UseView] = [],
        batch_cost: float = 0.0,
        cost_per_serving: float = 0.0,
        allergens: list[AllergenView] = [],
        used_in: list[RecipeRef] = [],
        unpriced: list[str] = [];
}

obj UseOptions {
    has ingredients: list[IngredientView] = [],
        recipes: list[RecipeRef] = [];
}

obj DraftItem {
    has name: str,
        quantity: float,
        unit: str,
        match_id: str = "",
        price: float = 0.0,
        allergens: list[str] = [],
        note: str = "";
}

obj RecipeDraft {
    has name: str,
        servings: int,
        steps: list[str] = [],
        items: list[DraftItem] = [];
}

obj DraftResult {
    has error: str = "",
        draft: RecipeDraft = RecipeDraft(name="", servings=1);
}

obj Substitute {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SubstituteResult {
    has allergen: str,
        error: str = "",
        brought_by: list[str] = [],
        suggestions: list[Substitute] = [];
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
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: int,
        cost: float;
}

obj ShoppingLine {
    has id: str,
        name: str,
        unit: str,
        qty: float,
        price: float,
        cost: float;
}

obj ShoppingList {
    has lines: list[ShoppingLine] = [],
        total: float = 0.0,
        unpriced: list[str] = [];
}

obj WeekView {
    has entries: list[PlanEntry] = [],
        shopping: ShoppingList = ShoppingList(),
        recipes: list[RecipeRef] = [];
}
