"""The recipe endpoints: a caller's recipes, what each uses, and the loops, costs, allergens and users that follow."""

import from stdjac { remove }

def clean_steps(steps: list[str]) -> list[str];

def check_recipe(id: str, name: str, servings: int) -> str;

def summary(r: Recipe) -> RecipeSummary;

def uses_of(r: Recipe) -> list[UseView];

def:prot list_recipes -> list[RecipeSummary];

def:prot get_recipe(id: str) -> RecipeDetail | None;

def:prot save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome;
