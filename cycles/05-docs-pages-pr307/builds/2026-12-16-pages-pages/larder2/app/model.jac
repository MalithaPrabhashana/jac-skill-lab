"""The values the server and the pages exchange: ingredients, recipes, plans and AI drafts."""

obj IngredientInfo {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str] = [],
        used_by: int = 0;
}

obj Saved {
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

obj UseInfo {
    has item_id: str,
        kind: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str] = [];
}

obj AllergenInfo {
    has allergen: str,
        trails: list[list[str]] = [];
}

obj UsedInInfo {
    has id: str,
        name: str,
        direct: bool;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str] = [],
        uses: list[UseInfo] = [],
        total_cost: float = 0.0,
        cost_per_serving: float = 0.0,
        allergens: list[AllergenInfo] = [],
        used_in: list[UsedInInfo] = [];
}

obj DraftItem {
    has name: str,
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

obj ImportResult {
    has ok: bool,
        error: str = "",
        draft: RecipeDraft | None = None;
}

obj Suggestion {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj SubstituteResult {
    has ok: bool,
        error: str = "",
        suggestions: list[Suggestion] = [];
}

obj PlanItem {
    has id: str,
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShopLine {
    has name: str,
        unit: str,
        qty: float,
        cost: float;
}

obj Shopping {
    has lines: list[ShopLine] = [],
        total: float = 0.0,
        meals: int = 0;
}
