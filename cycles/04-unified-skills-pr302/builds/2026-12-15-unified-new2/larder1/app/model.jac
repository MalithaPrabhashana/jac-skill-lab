"""The shapes the kitchen server and the pages pass each other, and the fixed units and allergens."""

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
        uses: int;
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

obj AllergenView {
    has allergen: str,
        direct: list[str],
        via: list[str],
        paths: list[str];
}

obj RecipeLink {
    has id: str,
        name: str,
        depth: int;
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        per_serving: float,
        allergens: list[str],
        used_in: int;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseView],
        total: float,
        per_serving: float,
        allergens: list[AllergenView],
        used_in: list[RecipeLink];
}

obj DraftItem {
    has name: str,
        qty: float,
        unit: str,
        match_id: str,
        price: float,
        allergens: list[str];
}

obj Draft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem],
        error: str;
}

obj Suggestion {
    has replaces: str,
        path: str,
        use_instead: str,
        reason: str;
}

obj Suggestions {
    has allergen: str,
        items: list[Suggestion],
        error: str;
}

obj PlanEntry {
    has id: str,
        day: str,
        recipe_id: str,
        recipe: str,
        servings: float,
        cost: float;
}

obj ShoppingLine {
    has id: str,
        name: str,
        unit: str,
        qty: float,
        price: float,
        cost: float,
        allergens: list[str],
        for_recipes: list[str];
}

obj ShoppingList {
    has lines: list[ShoppingLine],
        total: float,
        planned: int;
}
