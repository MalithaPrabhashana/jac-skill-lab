"""The values Larder's server and pages exchange, and the fixed lists of units, allergens and days."""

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
        used_in: list[str] = [];
}

def money(amount: float) -> str;

obj UseView {
    has kind: str,
        id: str,
        name: str,
        quantity: float,
        unit: str,
        cost: float,
        allergens: list[str] = [];
}

obj AllergenPath {
    has ingredient: str,
        via: list[str] = [];
}

obj AllergenView {
    has allergen: str,
        sources: list[AllergenPath] = [];
}

obj UsedInView {
    has id: str,
        name: str,
        depth: int;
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
        steps: list[str],
        uses: list[UseView],
        total_cost: float,
        cost_per_serving: float,
        allergens: list[AllergenView],
        used_in: list[UsedInView];
}

obj Choice {
    has id: str,
        name: str,
        kind: str,
        unit: str;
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
    has draft: Draft | None = None,
        error: str = "";
}

obj SubstituteView {
    has ingredient: str,
        via: list[str],
        substitute: str,
        reason: str;
}

obj SubstituteReply {
    has allergen: str,
        items: list[SubstituteView] = [],
        error: str = "";
}

def amount(quantity: float, unit: str) -> str;

obj PlanEntryView {
    has recipe_id: str,
        name: str,
        servings: float,
        cost: float;
}

obj DayView {
    has day: str,
        entries: list[PlanEntryView] = [];
}

obj WeekView {
    has days: list[DayView],
        total: float;
}

obj ShoppingItem {
    has id: str,
        name: str,
        unit: str,
        quantity: float,
        cost: float;
}

obj ShoppingList {
    has items: list[ShoppingItem],
        total: float,
        meals: int;
}
