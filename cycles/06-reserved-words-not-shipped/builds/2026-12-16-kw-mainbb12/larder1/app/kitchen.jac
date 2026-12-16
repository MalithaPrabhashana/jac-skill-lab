"""The larder's graph: ingredients and recipes under each cook's root, and what is worked out from them."""

import from stdjac { RemoteRejected }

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

def my_ingredient(id: str) -> Ingredient;

def my_recipe(id: str) -> Recipe;

def clean_allergens(given: list[str]) -> list[str];

def ingredient_view(i: Ingredient) -> IngredientView;

def path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe];

def loop_if_used(r: Recipe, sub: Recipe) -> list[str];

def batch_cost(r: Recipe, memo: dict[str, float]) -> float;

def cost_per_serving(r: Recipe) -> float;

def collect_sources(
    r: Recipe, path: list[str], found: list[tuple[str, str, list[str]]], depth: int
);

def allergen_info(r: Recipe) -> list[AllergenInfo];

def allergens_of(r: Recipe) -> list[str];

def used_in(r: Recipe) -> list[RecipeRef];

def recipe_summary(r: Recipe) -> RecipeSummary;

def recipe_detail(r: Recipe) -> RecipeDetail;

def my_plan_entry(id: str) -> PlanEntry;

def plan_items -> list[PlanItem];

def expand(
    r: Recipe,
    factor: float,
    need: dict[str, float],
    dish: str,
    dishes: dict[str, list[str]],
    depth: int,
);

def shopping -> ShoppingList;
