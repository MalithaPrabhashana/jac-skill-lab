"""What Larder keeps under each cook's root: ingredients, recipes, what each recipe uses, and the week plan."""

glob UNITS: list[str] = ["g", "ml", "piece"],
     ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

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

node PlanItem {
    has day: int,
        servings: float;
}

edge Plans: PlanItem --> Recipe {}

def my_ingredients -> list[Ingredient];

def my_recipes -> list[Recipe];

def find_ingredient(id: str) -> Ingredient | None;

def find_ingredient_named(called: str) -> Ingredient | None;

def find_recipe(id: str) -> Recipe | None;

def find_recipe_named(called: str) -> Recipe | None;
