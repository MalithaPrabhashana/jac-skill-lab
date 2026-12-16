"""The server's endpoints: each cook's larder, recipes and week, kept under their own root and seen by no one else."""

import threading;
import from stdjac { ByError, caller, remove }

glob writing: threading.Lock = threading.Lock();

def my_ingredients -> list[Ingredient];

def my_ingredient(id: str) -> Ingredient | None;

def:prot whoami -> str;

def:prot list_ingredients -> list[IngredientInfo];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;

def my_recipes -> list[Recipe];

def my_recipe(id: str) -> Recipe | None;

def name_taken(name: str, id: str) -> str;

def:prot list_recipes -> list[RecipeCard];

def:prot get_recipe(id: str) -> RecipeDetail | None;

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> Outcome;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome;

def:prot change_use(recipe_id: str, use_id: str, qty: float) -> Outcome;

def:prot remove_use(recipe_id: str, use_id: str) -> Outcome;

def ai_trouble(detail: str, doing: str) -> str;

def:prot parse_recipe(text: str) -> DraftResult;

def:prot save_draft(draft: Draft) -> Outcome;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SwapResult;

def my_week -> Week;

def my_plans -> list[Planned];

def:prot get_plan -> list[PlanEntry];

def:prot plan_recipe(recipe_id: str, day: int, servings: float) -> Outcome;

def:prot change_planned(entry_id: str, servings: float) -> Outcome;

def:prot unplan(entry_id: str) -> Outcome;

def:prot clear_plan -> Outcome;

def:prot shopping_list -> ShoppingList;
