"""Each user's larder as a graph: ingredients and recipes, and what a dish costs and holds however deep it goes."""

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
    has servings: float;
}

obj Trace {
    has allergen: str,
        ingredient: str,
        path: list[Recipe] = [];
}

walker FindUsers {
    has depth: dict[str, int] = {},
        via: dict[str, list[str]] = {},
        found: list[Recipe] = [];

    can climb with Recipe entry;
}

def clean_name(name: str) -> str;

def check_ingredient(name: str, unit: str, price: float, allergens: list[str]);

def find_ingredient(id: str) -> Ingredient;

def ingredient_named(name: str) -> Ingredient | None;

def ingredient_info(ing: Ingredient) -> IngredientInfo;

def:prot list_ingredients -> list[IngredientInfo];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo;

def:prot delete_ingredient(id: str) -> bool;

def find_recipe(id: str) -> Recipe;

def recipe_named(name: str) -> Recipe | None;

def check_recipe(name: str, servings: int);

def batch_cost(r: Recipe, memo: dict[str, float]) -> float;

def serving_cost(r: Recipe, memo: dict[str, float]) -> float;

def traces(r: Recipe) -> list[Trace];

def allergens_of(r: Recipe) -> list[str];

def path_between(start: Recipe, goal: Recipe) -> list[Recipe];

def users_of(r: Recipe) -> list[UsedIn];

def summary(r: Recipe, memo: dict[str, float]) -> RecipeSummary;

def detail(r: Recipe) -> RecipeDetail;

def use_ingredient(r: Recipe, ing: Ingredient, qty: float);

def use_recipe(r: Recipe, sub: Recipe, servings: float);

def:prot list_recipes -> list[RecipeSummary];

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot save_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str) -> bool;

def:prot add_use(recipe_id: str, kind: str, target_id: str, quantity: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail;
