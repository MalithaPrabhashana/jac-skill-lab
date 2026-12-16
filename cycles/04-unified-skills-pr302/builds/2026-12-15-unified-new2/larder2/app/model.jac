"""Types and fixed lists the server and the pages share: units, allergens, and views of the larder."""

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

obj Outcome {
    has ok: bool,
        error: str,
        id: str;
}

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_by: list[str];
}

obj UseView {
    has kind: str,
        id: str,
        name: str,
        quantity: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj AllergenSource {
    has ingredient: str,
        path: list[str];
}

obj AllergenView {
    has allergen: str,
        sources: list[AllergenSource];
}

obj RecipeLink {
    has id: str,
        name: str,
        depth: int,
        via: str;
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int;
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
        used_in: list[RecipeLink];
}

obj DraftItem {
    has name: str,
        quantity: float,
        unit: str,
        existing_id: str,
        price: float,
        allergens: list[str];
}

obj RecipeDraft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj DraftResult {
    has ok: bool,
        error: str,
        draft: RecipeDraft | None;
}

obj Substitution {
    has ingredient: str,
        brought_by: str,
        substitute: str,
        reason: str;
}

obj SubstituteResult {
    has ok: bool,
        error: str,
        suggestions: list[Substitution];
}

obj PlanEntryView {
    has id: str,
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShoppingItem {
    has id: str,
        name: str,
        unit: str,
        quantity: float,
        cost: float,
        dishes: list[str];
}

obj ShoppingList {
    has items: list[ShoppingItem],
        total: float,
        planned: int;
}
