"""What the server and the pages both name: the fixed lists, and the shapes of what crosses between them."""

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

def money(value: float) -> str;

def amount(qty: float) -> str;

obj Outcome {
    has ok: bool,
        message: str,
        id: str,
        loop: list[str];
}

obj IngredientInfo {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str],
        used_by: list[str];
}

obj RecipeInfo {
    has id: str,
        name: str,
        servings: int,
        uses: int,
        cost_per_serving: float,
        allergens: list[str];
}

obj UseLine {
    has kind: str,
        id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float;
}

obj AllergenSource {
    has via: str,
        chain: list[str];
}

obj AllergenInfo {
    has allergen: str,
        sources: list[AllergenSource];
}

obj RecipeRef {
    has id: str,
        name: str,
        direct: bool;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str],
        uses: list[UseLine],
        total_cost: float,
        cost_per_serving: float,
        allergens: list[AllergenInfo],
        used_in: list[RecipeRef];
}

obj DraftItem {
    has name: str,
        qty: float,
        unit: str,
        said: str,
        match_kind: str,
        match_id: str,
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

obj SwapIdea {
    has replaces: str,
        inside: str,
        suggestion: str,
        amount: str,
        reason: str;
}

obj SwapResult {
    has ok: bool,
        error: str,
        allergen: str,
        culprits: list[str],
        ideas: list[SwapIdea];
}

obj PlanItem {
    has id: str,
        day: str,
        recipe_id: str,
        recipe_name: str,
        servings: float,
        cost: float;
}

obj ShopItem {
    has id: str,
        name: str,
        unit: str,
        qty: float,
        price: float,
        cost: float,
        recipes: list[str];
}

obj ShoppingList {
    has items: list[ShopItem],
        total: float,
        meals: int;
}
