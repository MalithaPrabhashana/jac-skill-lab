"""What crosses between the server and the pages: the allergens and units Larder knows, and views of the larder."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

glob UNITS: list[str] = ["g", "ml", "piece"];

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_by: int = 0;
}

obj UseView {
    has kind: str,
        target_id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str];
}

obj RecipeRef {
    has id: str,
        name: str,
        direct: bool = True;
}

obj AllergenSource {
    has ingredient: str,
        path: list[str];
}

obj AllergenInfo {
    has allergen: str,
        in_own: bool,
        via: list[str],
        sources: list[AllergenSource];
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
        batch_cost: float,
        cost_per_serving: float,
        allergens: list[AllergenInfo],
        used_in: list[RecipeRef];
}

obj DraftItem {
    has name: str,
        quantity: float,
        unit: str,
        kind: str,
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

obj Substitute {
    has ingredient: str,
        substitute: str,
        reason: str;
}

sem Substitute = "One swap for an ingredient that brings the chosen allergen into the dish.";
sem Substitute.ingredient = "The ingredient to replace, named exactly as it was given.";
sem Substitute.substitute = "What to use instead, with an amount or ratio when it differs, such as "
    "'1 tbsp ground flax + 3 tbsp water per egg'. It must be free of the allergen.";
sem Substitute.reason = "One short sentence on why it works in this dish.";

glob DAYS: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

obj PlanItem {
    has id: str,
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: int,
        cost: float,
        allergens: list[str];
}

obj ShoppingLine {
    has ingredient_id: str,
        name: str,
        unit: str,
        qty: float,
        cost: float,
        dishes: list[str];
}

obj ShoppingList {
    has lines: list[ShoppingLine],
        total: float,
        meals: int;
}
