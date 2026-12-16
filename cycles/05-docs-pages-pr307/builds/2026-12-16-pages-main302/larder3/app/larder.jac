"""The larder server: each user's ingredients and recipes under their own root, what recipes use, and what they add up to."""

import from stdjac { RemoteRejected, remove }

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

node Recipe {
    has name: str,
        servings: int = 1,
        steps: list[str] = [];
}

edge Needs: Recipe --> Ingredient {
    has qty: float;
}

edge Includes: Recipe --> Recipe {
    has servings: float;
}

walker Rollup {
    has cost: dict[str, float] = {},
        needs: dict[str, dict[str, float]] = {},
        traces: dict[str, dict[str, list[str]]] = {};

    can descend with Recipe entry;
    can total with Recipe exit;
}

walker PathTo {
    has goal: str,
        came_from: dict[str, str] = {},
        names: dict[str, str] = {},
        seen: set[str] = set(),
        found: bool = False;

    can step with Recipe entry;
}

walker UsedIn {
    has seen: set[str] = set(),
        via: dict[str, str] = {},
        found: list[Recipe] = [];

    can climb with Recipe entry;
}

def ingredients -> list[Ingredient];

def find_ingredient(id: str) -> Ingredient;

def ingredient_named(called: str) -> Ingredient | None;

def ingredient_view(i: Ingredient) -> IngredientView;

def clean_allergens(given: list[str]) -> list[str];

def check_ingredient(name: str, unit: str, price: float);

def recipes -> list[Recipe];

def find_recipe(id: str) -> Recipe;

def recipe_named(called: str) -> Recipe | None;

def rollup(r: Recipe) -> Rollup;

def loop_through(user: Recipe, used: Recipe) -> list[str];

def used_in(r: Recipe) -> list[UsedInView];

def recipe_summary(r: Recipe, totals: Rollup) -> RecipeSummary;

def recipe_view(r: Recipe) -> RecipeView;

def check_recipe(name: str, servings: int);

def:prot list_ingredients -> list[IngredientView];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView;

def:prot delete_ingredient(id: str) -> bool;

def:prot list_recipes -> list[RecipeSummary];

def:prot get_recipe(id: str) -> RecipeView;

def:prot save_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeView;

def:prot delete_recipe(id: str) -> bool;

def:prot use_ingredient(recipe_id: str, ingredient_id: str, qty: float) -> RecipeView;

def:prot use_recipe(recipe_id: str, used_id: str, servings: float) -> RecipeView;

def:prot drop_use(recipe_id: str, used_id: str) -> RecipeView;
