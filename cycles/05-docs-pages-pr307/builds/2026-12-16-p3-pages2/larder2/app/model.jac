"""The values the server and the pages both hold: the fixed lists, and what each call sends and gives back."""

glob UNITS: list[str] = ["g", "ml", "piece"];

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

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
        message: str = "",
        id: str = "",
        loop: list[str] = [];
}

obj RecipeCard {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str] = [],
        uses: int = 0;
}

obj UseLine {
    has id: str,
        kind: str,
        target_id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float;
}

obj AllergenSource {
    has ingredient: str,
        via: list[str] = [];
}

obj AllergenTrail {
    has allergen: str,
        brought_by: list[str] = [],
        sources: list[AllergenSource] = [];
}

obj UsedIn {
    has id: str,
        name: str,
        direct: bool;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str] = [],
        uses: list[UseLine] = [],
        total_cost: float = 0.0,
        cost_per_serving: float = 0.0,
        allergens: list[AllergenTrail] = [],
        used_in: list[UsedIn] = [];
}

obj DraftItem {
    has name: str,
        kind: str = "ingredient",
        qty: float = 0.0,
        unit: str = "g",
        match_id: str = "",
        price: float = 0.0,
        allergens: list[str] = [],
        note: str = "";
}

obj Draft {
    has name: str = "",
        servings: int = 1,
        steps: list[str] = [],
        items: list[DraftItem] = [];
}

obj DraftReply {
    has ok: bool,
        error: str = "",
        draft: Draft | None = None;
}

obj Substitute {
    has replaces: str,
        found_in: str,
        suggestion: str,
        reason: str;
}

obj SubstituteReply {
    has ok: bool,
        error: str = "",
        allergen: str = "",
        items: list[Substitute] = [];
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
        price: float,
        cost: float,
        allergens: list[str] = [];
}

obj ShoppingList {
    has lines: list[ShoppingLine] = [],
        total: float = 0.0,
        meals: int = 0;
}
