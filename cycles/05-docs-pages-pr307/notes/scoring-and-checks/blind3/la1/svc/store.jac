"""The kept graph of each cook: ingredients, recipes and what they use, and the week's plan, found under their root."""

node Ingredient {
    has name: str,
        unit: str = "g",
        price: float = 0.0,
        allergens: list[str] = [];
}

node Recipe {
    has name: str,
        servings: int = 1,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has qty: float = 0.0;
}

edge UsesRecipe: Recipe --> Recipe {
    has servings: float = 1.0;
}

node PlanEntry {
    has day: int = 0,
        servings: float = 1.0;
}

edge Cooks: PlanEntry --> Recipe {}

def find_ingredient(id: str) -> Ingredient | None;

def find_recipe(id: str) -> Recipe | None;

def ingredient_named(called: str) -> Ingredient | None;

def recipe_named(called: str) -> Recipe | None;
