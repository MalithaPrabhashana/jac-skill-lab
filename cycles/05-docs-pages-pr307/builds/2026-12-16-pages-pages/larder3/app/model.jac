"""What crosses between the server and the pages: ingredients, recipes, plans and AI answers as plain records."""

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str] = [],
        used_in: int = 0;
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
    has allergen: str,
        direct: list[str] = [],
        recipes: list[str] = [],
        paths: list[str] = [];
}

obj RecipeRef {
    has id: str,
        name: str,
        direct: bool,
        path: str = "";
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str] = [],
        uses: list[UseView] = [],
        total_cost: float = 0.0,
        cost_per_serving: float = 0.0,
        allergens: list[AllergenSource] = [],
        used_in: list[RecipeRef] = [];
}

obj DraftItem {
    has name: str,
        quantity: float,
        unit: str,
        ingredient_id: str = "",
        is_new: bool = True,
        price: float = 0.0,
        allergens: list[str] = [];
}

obj RecipeDraft {
    has name: str,
        servings: int,
        steps: list[str] = [],
        items: list[DraftItem] = [];
}

obj DraftAnswer {
    has ok: bool,
        error: str = "",
        draft: RecipeDraft | None = None;
}

obj Suggestion {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SubstituteAnswer {
    has ok: bool,
        error: str = "",
        culprits: list[str] = [],
        suggestions: list[Suggestion] = [];
}

sem Suggestion.ingredient = "The ingredient being replaced, by its name as given.";
sem Suggestion.substitute = "The substitute, with an amount where it differs, such as '200 ml oat "
    "milk'.";
sem Suggestion.reason = "One short sentence on why it works in this dish.";

obj PlanEntryView {
    has id: str,
        day: int,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShoppingLine {
    has ingredient_id: str,
        name: str,
        unit: str,
        qty: float,
        cost: float,
        dishes: list[str] = [];
}

obj ShoppingList {
    has lines: list[ShoppingLine] = [],
        total: float = 0.0,
        meals: int = 0;
}
