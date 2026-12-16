"""What each caller's graph holds: ingredients, recipes and the uses joining them, and the week plan."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     UNITS: list[str] = ["g", "ml", "piece"],
     DAYS: list[str] = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

node Recipe {
    has name: str,
        servings: int,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has qty: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has qty: float;
}

node PlanEntry {
    has day: str,
        servings: int;
}

edge Planned: PlanEntry --> Recipe {}
