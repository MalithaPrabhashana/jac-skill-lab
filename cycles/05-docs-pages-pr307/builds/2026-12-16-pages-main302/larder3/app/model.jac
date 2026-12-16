"""The values the server and the pages share: the larder's ingredients as a page sees them, and the fixed lists."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

glob UNITS: list[str] = ["g", "ml", "piece"];

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_in: list[str] = [];
}

def money(value: float) -> str;

def amount(qty: float) -> str;

def unit_price(value: float) -> str;

obj UseView {
    has id: str,
        kind: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj AllergenTrace {
    has allergen: str,
        direct: bool,
        recipes: list[str],
        paths: list[str];
}

obj UsedInView {
    has id: str,
        name: str,
        through: str;
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int;
}

obj RecipeView {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseView],
        cost_total: float,
        cost_per_serving: float,
        allergens: list[AllergenTrace],
        used_in: list[UsedInView];
}

obj DraftItem {
    has original: str = "",
        name: str,
        kind: str = "new",
        target: str = "",
        qty: float,
        unit: str,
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

obj Suggestion {
    has ingredient: str,
        via: str,
        substitute: str,
        reason: str;
}

obj SuggestionReply {
    has allergen: str,
        suggestions: list[Suggestion] = [],
        error: str = "";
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
        recipe_id: str,
        recipe: str,
        servings: float,
        cost: float;
}

obj DayView {
    has day: str,
        meals: list[MealView];
}

obj PlanView {
    has days: list[DayView],
        total: float;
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
