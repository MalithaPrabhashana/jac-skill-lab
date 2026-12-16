"""The server: each user's larder of ingredients, their recipes and the recipes they use, and their week plan."""

import from stdjac { RemoteRejected }

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

node Recipe {
    has name: str,
        servings: int = 1,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has qty: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has qty: float;
}

node PlanEntry {
    has day: str,
        servings: int = 1;
}

edge Plans: PlanEntry --> Recipe {}

walker UsedIn {
    has trail: dict[str, list[str]] = {},
        found: list[Recipe] = [];

    can climb with Recipe entry;
}

def clean_name(text: str) -> str;

def find_recipe(id: str) -> Recipe;

def used_in_paths(r: Recipe) -> UsedIn;

def expand(r: Recipe, factor: float, totals: dict[str, float], seen: list[str]);

def cost_of(r: Recipe, servings: float) -> float;

def allergens_of(r: Recipe) -> list[AllergenView];

def collect_paths(r: Recipe, trail: list[str], found: dict[str, list[list[str]]], depth: int);

def recipe_summary(r: Recipe) -> RecipeSummary;

def recipe_detail(r: Recipe) -> RecipeDetail;

def check_servings(servings: int);

def clean_steps(steps: list[str]) -> list[str];

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary;

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str) -> bool;

def:prot save_draft(draft: RecipeDraft) -> RecipeSummary;

def:prot set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail;

def find_ingredient(id: str) -> Ingredient;

def ingredient_view(ing: Ingredient) -> IngredientView;

def:prot list_ingredients -> list[IngredientView];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView;

def:prot delete_ingredient(id: str) -> bool;

def plan_view(meal: PlanEntry) -> PlanView | None;

def plan_views -> list[PlanView];

def:prot get_plan -> list[PlanView];

def:prot add_to_plan(day: str, recipe_id: str, servings: int) -> list[PlanView];

def:prot set_plan_servings(id: str, servings: int) -> list[PlanView];

def:prot remove_from_plan(id: str) -> list[PlanView];

def:prot clear_plan -> list[PlanView];

def:prot shopping_list -> ShoppingList;
