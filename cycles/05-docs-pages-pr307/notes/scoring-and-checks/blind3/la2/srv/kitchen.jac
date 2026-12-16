"""The kitchen server: each cook's ingredients and recipes, kept under their own root."""

import from stdjac { jobj }

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

def own_ingredient(id: str) -> Ingredient | None;

def ingredient_view(i: Ingredient) -> IngredientView;

def check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> str;

def:prot list_ingredients -> list[IngredientView];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;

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

obj Need {
    has ingredient: Ingredient,
        qty: float;
}

walker UsedIn {
    has start: str,
        seen: set[str] = set(),
        found: list[Recipe] = [];

    can climb with Recipe entry;
}

def own_recipe(id: str) -> Recipe | None;

def needs(r: Recipe, servings: float, into: dict[str, Need], depth: int = 0);

def cost_of(r: Recipe, servings: float) -> float;

def allergen_trails(r: Recipe, trail: list[str], out: dict[str, list[list[str]]], depth: int = 0);

def allergens_of(r: Recipe) -> list[str];

def path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe];

def users_of(r: Recipe) -> list[Recipe];

def summary_of(r: Recipe) -> RecipeSummary;

def:prot list_recipes -> list[RecipeSummary];

def:prot save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot get_recipe(id: str) -> RecipeDetail | None;

def:prot add_use(recipe_id: str, target_id: str, qty: float) -> Outcome;

def:prot remove_use(recipe_id: str, target_id: str) -> Outcome;
