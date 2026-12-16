"""The endpoints a signed-in cook calls: their larder, recipes, week plan and shopping list, only ever their own."""

import from stdjac { RemoteRejected }

def ingredient_info(i: Ingredient) -> IngredientInfo;

def:prot list_ingredients -> list[IngredientInfo];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientInfo;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo;

def:prot delete_ingredient(id: str) -> str;

def recipe_card(r: Recipe) -> RecipeCard;

def recipe_detail(r: Recipe) -> RecipeDetail;

def:prot list_recipes -> list[RecipeCard];

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str) -> str;

def:prot add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail;

def plan_entries -> list[PlanEntry];

def check_servings(servings: float) -> float;

def find_planned(id: str) -> Planned;

def:prot get_plan -> list[PlanEntry];

def:prot plan_recipe(day: int, recipe_id: str, servings: float) -> list[PlanEntry];

def:prot set_planned_servings(id: str, servings: float) -> list[PlanEntry];

def:prot unplan(id: str) -> list[PlanEntry];

def:prot clear_plan -> list[PlanEntry];

def:prot shopping_list -> ShoppingList;
