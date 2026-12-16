"""The larder server: each account's ingredients, recipes and week plan, kept under the caller's own root."""

import from stdjac { remove }

glob UNITS: list[str] = ["g", "ml", "piece"],
     ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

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

node Meal {
    has day: int,
        servings: int = 1;
}

edge Cooks: Meal --> Recipe {}

def clean_allergens(given: list[str]) -> list[str];

def check_ingredient(name: str, unit: str, price: float, except_id: str) -> str;

def find_ingredient(id: str) -> Ingredient | None;

def ingredient_view(ing: Ingredient) -> IngredientView;

def:prot list_ingredients -> list[IngredientView];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;

walker FindUsers {
    has start: str,
        seen: set[str] = set(),
        trail: dict[str, list[str]] = {},
        found: list[UsedInView] = [];

    can climb with Recipe entry;
}

def clean_steps(steps: list[str]) -> list[str];

def check_recipe(name: str, servings: int, except_id: str) -> str;

def find_recipe(id: str) -> Recipe | None;

def batch_cost(r: Recipe, memo: dict[str, float]) -> float;

def allergen_paths(r: Recipe, trail: list[str], out: dict[str, list[list[str]]]);

def allergens_of(r: Recipe) -> list[str];

def allergen_sources(r: Recipe) -> list[AllergenSource];

def path_down(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe];

def users_of(r: Recipe) -> list[UsedInView];

def use_views(r: Recipe, memo: dict[str, float]) -> list[UseView];

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> Outcome;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot recipe_detail(id: str) -> RecipeDetail | None;

def:prot add_use(recipe_id: str, kind: str, target_id: str, quantity: float) -> Outcome;

def:prot set_use_quantity(recipe_id: str, use_id: str, quantity: float) -> Outcome;

def:prot remove_use(recipe_id: str, use_id: str) -> Outcome;

def find_meal(id: str) -> Meal | None;

def expand(
    r: Recipe,
    factor: float,
    dish: str,
    amounts: dict[str, float],
    dishes: dict[str, list[str]],
    found: dict[str, Ingredient],
    depth: int,
);

def:prot list_meals -> list[MealView];

def:prot add_meal(day: int, recipe_id: str, servings: int) -> Outcome;

def:prot set_meal_servings(id: str, servings: int) -> Outcome;

def:prot remove_meal(id: str) -> Outcome;

def:prot shopping_list -> ShoppingList;
