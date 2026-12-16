"""The endpoints a signed-in cook calls: their larder, recipes, AI help, week plan and shopping list."""

import from stdjac { RemoteRejected, remove }

def check_ingredient(name: str, unit: str, price: float) -> str;

def:prot list_ingredients -> list[IngredientView];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientView;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView;

def:prot delete_ingredient(id: str) -> bool;

def check_recipe(name: str, servings: int) -> str;

def clean_steps(steps: list[str]) -> list[str];

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> str;

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str) -> bool;

def:prot add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail;

def:prot draft_from_text(text: str) -> RecipeDraft;

def:prot save_draft(draft: RecipeDraft) -> str;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> list[Substitute];

def:prot list_plan -> list[PlanItem];

def:prot plan_recipe(day: str, recipe_id: str, servings: int) -> list[PlanItem];

def:prot set_plan_servings(id: str, servings: int) -> list[PlanItem];

def:prot unplan(id: str) -> list[PlanItem];

def:prot clear_plan -> list[PlanItem];

def:prot shopping_list -> ShoppingList;
