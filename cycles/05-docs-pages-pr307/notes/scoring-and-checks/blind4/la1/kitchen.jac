"""The caller's kitchen as a graph: ingredients and recipes under their root, and the uses that join them."""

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

node PlanEntry {
    has day: str,
        servings: float;
}

edge Plans: PlanEntry --> Recipe {}

def find_ingredient(id: str) -> Ingredient | None;

def ingredient_named(called: str) -> Ingredient | None;

def find_recipe(id: str) -> Recipe | None;

def recipe_named(called: str) -> Recipe | None;

def ingredient_view(i: Ingredient) -> IngredientView;

walker UsedIn {
    has start: str,
        seen: list[str] = [],
        reports: list[Recipe] = [];

    can climb with Recipe entry;
}

def used_in(r: Recipe) -> list[RecipeRef];

def path_down(top: Recipe, target: Recipe, seen: list[str]) -> list[Recipe];

def loop_if_used(parent: Recipe, child: Recipe) -> list[str];

def batch_cost(r: Recipe) -> float;

def serving_cost(r: Recipe) -> float;

def allergen_paths(r: Recipe) -> dict[str, list[list[str]]];

def allergen_sources(r: Recipe) -> list[AllergenSource];

def allergens_of(r: Recipe) -> list[str];

def expand(r: Recipe, batches: float, into: dict[str, float]);
