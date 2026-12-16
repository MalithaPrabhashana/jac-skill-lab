"""The recipes server: recipes that use ingredients and other recipes, their cost and allergens at any depth, and no loops."""

import from stdjac { remove }

obj Hop {
    has at: Recipe,
        trail: list[str] = [];
}

def check_recipe(name: str, servings: int, steps: list[str]) -> str;

def clean_steps(steps: list[str]) -> list[str];

def total_cost(r: Recipe, path: list[str]) -> float;

def per_serving(r: Recipe) -> float;

def allergen_paths(r: Recipe, path: list[str]) -> dict[str, list[list[str]]];

def allergens_of(r: Recipe) -> list[str];

def allergen_sources(r: Recipe) -> list[AllergenSource];

def path_between(start: Recipe, goal: Recipe, seen: list[str]) -> list[Recipe];

def loop_if_used(parent: Recipe, child: Recipe) -> list[str];

def users_of(r: Recipe) -> list[RecipeRef];

def summary(r: Recipe) -> RecipeSummary;

def detail(r: Recipe) -> RecipeDetail;

def needs_of(r: Recipe, servings: float, path: list[str]) -> dict[str, float];

def:prot list_recipes -> list[RecipeSummary];

def:prot recipe_detail(id: str) -> RecipeDetail | None;

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> Outcome;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot add_use(recipe_id: str, target_id: str, qty: float) -> Outcome;

def:prot remove_use(recipe_id: str, target_id: str) -> Outcome;
