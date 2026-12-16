"""The signed-in cook's endpoints for recipes: making and changing them, and what each one uses."""

import from stdjac { remove }

def:prot list_recipes -> list[RecipeCard];

def:prot open_recipe(id: str) -> RecipeDetail | None;

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> Saved;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Saved;

def:prot delete_recipe(id: str) -> Saved;

def:prot add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Saved;

def:prot update_use(recipe_id: str, use_id: str, qty: float) -> Saved;

def:prot remove_use(recipe_id: str, use_id: str) -> Saved;
