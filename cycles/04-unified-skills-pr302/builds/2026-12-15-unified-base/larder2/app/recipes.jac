"""Recipes and what they use: costs and allergens worked out at any depth, loops refused, and where a recipe is used."""

import from stdjac { RemoteRejected, remove }

def my_recipes -> list[Recipe];

def find_recipe(id: str) -> Recipe;

def recipe_named(name: str) -> Recipe | None;

def check_servings(servings: int) -> int;

def clean_steps(steps: list[str]) -> list[str];

def ingredient_quantity(r: Recipe, i: Ingredient) -> float;

def recipe_servings(r: Recipe, sub: Recipe) -> float;

def total_cost(r: Recipe, memo: dict[str, float]) -> float;

def allergen_chains(
    r: Recipe, memo: dict[str, dict[str, list[list[str]]]]
) -> dict[str, list[list[str]]];

def loop_through(start: Recipe, target: Recipe) -> list[Recipe];

def users_of(r: Recipe) -> list[UsedIn];

def summary(r: Recipe) -> RecipeSummary;

def detail(r: Recipe) -> RecipeDetail;

def expand(
    r: Recipe, servings: float, totals: dict[str, float], found: dict[str, Ingredient], depth: int
);

def:prot list_recipes -> list[RecipeSummary];

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str) -> bool;

def:prot set_use(id: str, kind: str, target: str, quantity: float) -> RecipeDetail;

def:prot remove_use(id: str, kind: str, target: str) -> RecipeDetail;
