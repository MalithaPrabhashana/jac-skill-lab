"""The shapes the server and the pages exchange: ingredients, recipes, plans, shopping lists and AI drafts."""

obj Outcome {
    has ok: bool,
        error: str = "",
        id: str = "",
        loop: list[str] = [];
}

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_by: list[str] = [];
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int,
        used_in: int;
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
    has allergen: str,
        direct: list[str],
        via: list[str],
        paths: list[str];
}

obj UsedInView {
    has id: str,
        name: str,
        direct: bool,
        path: str;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseView],
        total_cost: float,
        cost_per_serving: float,
        allergens: list[AllergenSource],
        used_in: list[UsedInView];
}

obj Choice {
    has id: str,
        name: str,
        unit: str;
}

obj DraftItem {
    has name: str,
        qty: float,
        unit: str,
        existing_id: str,
        price: float,
        allergens: list[str];
}

obj Draft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj DraftResult {
    has ok: bool,
        error: str,
        draft: Draft | None;
}

obj Substitute {
    has ingredient: str,
        path: str,
        substitute: str,
        reason: str;
}

obj SubstituteResult {
    has ok: bool,
        error: str,
        allergen: str,
        items: list[Substitute];
}

obj PlanEntry {
    has id: str,
        day: int,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShoppingItem {
    has id: str,
        name: str,
        unit: str,
        qty: float,
        price: float,
        cost: float,
        recipes: list[str];
}

obj ShoppingList {
    has items: list[ShoppingItem],
        total: float,
        meals: int;
}
