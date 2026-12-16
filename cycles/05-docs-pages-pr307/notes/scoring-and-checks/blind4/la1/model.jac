"""The values that cross between the server and the pages: the larder, recipes, the week and what the AI drafts."""

glob UNITS: list[str] = ["g", "ml", "piece"],
     ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     DAYS: list[str] = [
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
        error: str = "",
        id: str = "";
}

obj IngredientView {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_in: list[str];
}

obj RecipeRef {
    has id: str,
        name: str,
        direct: bool = True;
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
        direct: bool,
        recipes: list[str],
        paths: list[list[str]];
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseView],
        batch_cost: float,
        cost_per_serving: float,
        allergens: list[AllergenSource],
        used_in: list[RecipeRef];
}

obj DraftItem {
    has name: str,
        link: str = "",
        qty: str = "",
        unit: str = "g",
        price: str = "0",
        allergens: list[str] = [],
        note: str = "";
}

obj Draft {
    has name: str,
        servings: int,
        steps: list[str],
        items: list[DraftItem];
}

obj DraftResult {
    has ok: bool,
        error: str = "",
        draft: Draft | None = None;
}

obj Substitute {
    has ingredient: str,
        suggestion: str,
        reason: str;
}

obj SubstituteResult {
    has ok: bool,
        error: str = "",
        allergen: str = "",
        brought_by: list[str] = [],
        items: list[Substitute] = [];
}

def qty_text(x: float) -> str;

obj PlanItem {
    has id: str,
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShoppingLine {
    has id: str,
        name: str,
        unit: str,
        qty: float,
        cost: float,
        allergens: list[str];
}

obj ShoppingList {
    has lines: list[ShoppingLine],
        total: float,
        meals: int;
}
