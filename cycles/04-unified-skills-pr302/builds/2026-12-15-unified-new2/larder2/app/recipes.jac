"""Recipes and what they use: making and changing them, refusing loops, and cost, allergens and "used in" at any depth."""

import from stdjac { remove }

walker UsedIn {
    has found: list[RecipeLink] = [],
        depth: dict[str, int] = {},
        via: dict[str, str] = {};

    can climb with Recipe entry;
}

def find_recipe(id: str) -> Recipe | None;

def recipe_named(called: str) -> Recipe | None;

def clean_steps(steps: list[str]) -> list[str];

def check_recipe(name: str, servings: int, own_id: str) -> str;

def ingredient_quantity(r: Recipe, i: Ingredient) -> float;

def recipe_servings_used(r: Recipe, sub: Recipe) -> float;

def total_cost(r: Recipe, memo: dict[str, float], visiting: set[str]) -> float;

def gather_allergens(
    r: Recipe, path: list[str], into: dict[str, list[AllergenSource]], visiting: set[str]
);

def allergens_of(r: Recipe) -> list[AllergenView];

def loop_path(start: Recipe, goal: Recipe, seen: set[str]) -> list[str];

def summary(r: Recipe, memo: dict[str, float]) -> RecipeSummary;

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> Outcome;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot set_use(recipe_id: str, kind: str, target_id: str, quantity: float) -> Outcome;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome;

def:prot recipe_detail(id: str) -> RecipeDetail | None;
