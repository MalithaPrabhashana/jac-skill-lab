"""The signed-in cook's endpoints for their larder and recipes: each call reads and changes only the caller's own graph."""

import from stdjac { remove }

def:prot ingredients -> list[IngredientView];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;

def:prot recipes -> list[RecipeSummary];

def:prot recipe_detail(id: str) -> RecipeDetail | None;

def:prot save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot add_use(recipe_id: str, target_id: str, quantity: float) -> Outcome;

def:prot change_use(recipe_id: str, use_id: str, quantity: float) -> Outcome;

def:prot remove_use(recipe_id: str, use_id: str) -> Outcome;
