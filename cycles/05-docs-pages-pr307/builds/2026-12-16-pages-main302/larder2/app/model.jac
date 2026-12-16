"""What crosses between the server and the pages: the larder's records, the fixed lists, and the shapes of replies."""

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

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_in: int;
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str],
        uses: int;
}

obj UseView {
    has id: str,
        kind: str,
        target_id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj AllergenPath {
    has via_id: str,
        via: str,
        chain: list[str],
        ingredient: str;
}

obj AllergenView {
    has allergen: str,
        paths: list[AllergenPath];
}

obj UsedInView {
    has id: str,
        name: str,
        direct: bool,
        through: list[str];
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseView],
        cost: float,
        cost_per_serving: float,
        allergens: list[AllergenView],
        used_in: list[UsedInView];
}

obj DraftItem {
    has name: str,
        qty: float,
        unit: str,
        match_id: str,
        price: float,
        allergens: list[str];
}

obj RecipeDraft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj DraftReply {
    has ok: bool,
        error: str,
        draft: RecipeDraft | None;
}

obj Substitute {
    has ingredient: str,
        replacement: str,
        reason: str;
}

obj SubstituteReply {
    has ok: bool,
        error: str,
        allergen: str,
        items: list[Substitute];
}

obj PlanEntry {
    has id: str,
        recipe_id: str,
        recipe: str,
        servings: float,
        cost: float,
        allergens: list[str];
}

obj PlanDay {
    has day: str,
        entries: list[PlanEntry],
        cost: float;
}

obj ShoppingLine {
    has id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj ShoppingList {
    has lines: list[ShoppingLine],
        total: float,
        planned: int;
}
