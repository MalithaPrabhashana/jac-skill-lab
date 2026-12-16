"""The values the server and the pages trade: ingredients, recipes, plans and the answers of each change."""

obj Outcome {
    has ok: bool,
        message: str = "",
        id: str = "";
}

obj IngredientInfo {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str] = [],
        used_in: list[str] = [];
}

obj AllergenSource {
    has allergen: str,
        via: str = "",
        path: list[str] = [],
        ingredient: str = "";
}

obj RecipeRef {
    has id: str,
        name: str,
        direct: bool = True,
        path: list[str] = [];
}

obj UseLine {
    has kind: str,
        id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float = 0.0,
        allergens: list[str] = [];
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str] = [],
        uses: int = 0,
        used_in: int = 0;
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
        used_in: list[RecipeRef] = [],
        unpriced: list[str] = [];
}

obj DraftItem {
    has name: str,
        qty: float,
        unit: str = "g",
        match_id: str = "",
        price: float = 0.0,
        allergens: list[str] = [];
}

obj DraftRecipe {
    has name: str,
        servings: int = 1,
        steps: list[str] = [],
        items: list[DraftItem] = [];
}

obj DraftReply {
    has ok: bool,
        error: str = "",
        draft: DraftRecipe | None = None;
}

obj Substitute {
    has replaces: str,
        suggestion: str,
        reason: str;
}

obj SubstituteReply {
    has ok: bool,
        error: str = "",
        allergen: str = "",
        sources: list[str] = [],
        suggestions: list[Substitute] = [];
}

obj PlanEntry {
    has id: str,
        recipe_id: str,
        recipe: str,
        servings: float,
        cost: float = 0.0;
}

obj PlanDay {
    has day: str,
        entries: list[PlanEntry] = [],
        cost: float = 0.0;
}

obj ShoppingLine {
    has id: str,
        name: str,
        qty: float,
        unit: str,
        price: float,
        cost: float,
        for_dishes: list[str] = [];
}

obj ShoppingList {
    has lines: list[ShoppingLine] = [],
        total: float = 0.0,
        dishes: int = 0,
        unpriced: list[str] = [];
}
