"""The kept graph's types: ingredients, recipes and the uses between them, with finders over the caller's own root."""

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     UNITS: list[str] = ["g", "ml", "piece"];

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
    has servings: float;
}

def my_ingredients -> list[Ingredient];

def find_ingredient(id: str) -> Ingredient | None;

def ingredient_named(name: str) -> Ingredient | None;

def my_recipes -> list[Recipe];

def find_recipe(id: str) -> Recipe | None;

def recipe_named(name: str) -> Recipe | None;

node PlanEntry {
    has day: int,
        servings: float;
}

edge Cooks: PlanEntry --> Recipe {}

def my_plan -> list[PlanEntry];

def find_entry(id: str) -> PlanEntry | None;
