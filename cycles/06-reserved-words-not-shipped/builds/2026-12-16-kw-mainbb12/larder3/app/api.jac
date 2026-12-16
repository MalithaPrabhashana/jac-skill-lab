"""The signed-in cook's endpoints: their larder, their recipes and their week plan, all under their own root."""

import from stdjac { ByError, RemoteRejected }

def own_ingredient(id: str) -> Ingredient;

def ingredient_named(name: str) -> Ingredient | None;

def:prot list_ingredients -> list[IngredientView];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView;

def:prot delete_ingredient(id: str);

def own_recipe(id: str) -> Recipe;

def recipe_named(name: str) -> Recipe | None;

def clean_steps(steps: list[str]) -> list[str];

def check_recipe_fields(id: str, name: str, servings: int) -> str;

def:prot list_recipes -> list[RecipeSummary];

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> str;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str);

def:prot recipe_choices(id: str) -> list[Choice];

def:prot set_use(recipe_id: str, target_id: str, quantity: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, target_id: str) -> RecipeDetail;

def ai_trouble(e: Exception) -> str;

def:prot draft_recipe(text: str) -> DraftReply;

def:prot save_draft(draft: Draft) -> str;

def:prot suggest_substitutes(recipe_id: str, allergen: str) -> SubstituteReply;

def week_days -> list[Day];

def week_view -> WeekView;

def:prot get_week -> WeekView;

def:prot plan_recipe(day: str, recipe_id: str, servings: float) -> WeekView;

def:prot unplan_recipe(day: str, recipe_id: str) -> WeekView;

def:prot clear_week -> WeekView;

def:prot shopping_list -> ShoppingList;
