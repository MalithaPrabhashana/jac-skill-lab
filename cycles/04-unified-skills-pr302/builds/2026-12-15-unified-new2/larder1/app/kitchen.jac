"""The graph each cook keeps under their own root: ingredients, recipes, the uses joining them, and the week's plan."""

import from stdjac { RemoteRejected }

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
    has qty: float = 0.0;
}

node PlanItem {
    has day: str,
        servings: float = 1.0;
}

edge Cooks: PlanItem --> Recipe {}

def my_ingredients -> list[Ingredient];

def my_recipes -> list[Recipe];

def find_ingredient(id: str) -> Ingredient;

def find_recipe(id: str) -> Recipe;

def clean_name(name: str, what: str) -> str;

def clean_allergens(given: list[str]) -> list[str];
