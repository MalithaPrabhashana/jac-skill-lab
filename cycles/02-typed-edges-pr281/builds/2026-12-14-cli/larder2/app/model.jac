"""What the server and the pages share: the allergens, the units, and the shapes of what crosses between them."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     UNITS: list[str] = ["g", "ml", "piece"];

obj Outcome {
    has ok: bool,
        message: str = "",
        id: str = "";
}

obj IngredientRow {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str] = [],
        used_in: int = 0;
}

obj RecipeRow {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float = 0.0,
        allergens: list[str] = [],
        uses: int = 0,
        used_in: int = 0;
}

obj UseRow {
    has id: str,
        kind: str,
        target: str,
        name: str,
        qty: float,
        unit: str,
        line_cost: float = 0.0;
}

obj Source {
    has kind: str,
        id: str,
        name: str,
        ingredients: list[str] = [];
}

obj AllergenInfo {
    has allergen: str,
        sources: list[Source] = [];
}

obj UsedInRow {
    has id: str,
        name: str,
        depth: int,
        via: list[str] = [];
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str] = [],
        uses: list[UseRow] = [],
        batch_cost: float = 0.0,
        cost_per_serving: float = 0.0,
        allergens: list[AllergenInfo] = [],
        used_in: list[UsedInRow] = [];
}

obj DraftItem {
    has name: str,
        qty: float,
        unit: str,
        existing: str = "",
        price: float = 0.0,
        allergens: list[str] = [],
        note: str = "";
}

obj Draft {
    has ok: bool,
        error: str = "",
        name: str = "",
        servings: int = 1,
        steps: list[str] = [],
        items: list[DraftItem] = [];
}

obj Swap {
    has ingredient: str,
        substitute: str,
        reason: str;
}

obj Advice {
    has ok: bool,
        error: str = "",
        allergen: str = "",
        culprits: list[str] = [],
        swaps: list[Swap] = [];
}

glob DAYS: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

obj PlanEntry {
    has id: str,
        recipe_id: str,
        name: str,
        servings: float,
        cost: float = 0.0;
}

obj PlanDay {
    has index: int,
        name: str,
        entries: list[PlanEntry] = [],
        cost: float = 0.0;
}

obj Week {
    has days: list[PlanDay] = [],
        total: float = 0.0;
}

obj ShopLine {
    has id: str,
        name: str,
        unit: str,
        qty: float,
        price: float,
        cost: float,
        dishes: list[str] = [],
        got: bool = False;
}

obj ShoppingList {
    has lines: list[ShopLine] = [],
        total: float = 0.0,
        meals: int = 0;
}
