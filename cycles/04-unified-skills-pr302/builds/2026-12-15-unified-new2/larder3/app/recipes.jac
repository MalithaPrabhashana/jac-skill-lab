"""The caller's recipes: making and changing them, what each uses, its page's figures, and the loops it refuses."""

import from stdjac { remove }

def clean_steps(steps: list[str]) -> list[str];

def check_recipe(name: str, servings: int) -> str;

def summary_of(r: Recipe) -> RecipeSummary;

def:prot list_recipes -> list[RecipeSummary];

def:prot recipe_choices -> list[Choice];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> Outcome;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome;

def:prot get_recipe(id: str) -> RecipeDetail | None;
