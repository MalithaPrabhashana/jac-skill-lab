"""The endpoints a signed-in cook calls: the larder, recipes, AI drafts, the week plan and the shopping list."""

import from stdjac { RemoteRejected, remove }

def:prot list_ingredients -> list[IngredientInfo];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo;

def:prot delete_ingredient(id: str) -> bool;

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary;

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str) -> bool;

def:prot add_use(recipe_id: str, kind: str, target_id: str, quantity: float) -> RecipeDetail;

def:prot update_use(recipe_id: str, edge_id: str, quantity: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, edge_id: str) -> RecipeDetail;

def owned_recipe(id: str) -> Recipe;

def clean_steps(steps: list[str]) -> list[str];
