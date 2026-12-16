"""The larder's graph under each cook's root: ingredients, recipes that use them and each other, and what follows."""

node Ingredient {
    has name: str,
        unit: str = "g",
        price: float = 0.0,
        allergens: list[str] = [];
}

node Recipe {
    has name: str,
        servings: int = 1,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has qty: float = 0.0;
}

edge UsesRecipe: Recipe --> Recipe {
    has servings: float = 1.0;
}

node Week {}

edge Planned: Week --> Recipe {
    has day: str = "Monday",
        servings: float = 1.0;
}

walker FindUsers {
    has seen: set[str] = set(),
        reports: list[Recipe] = [];

    can climb with Recipe entry;
}

def my_ingredients -> list[Ingredient];

def find_ingredient(id: str) -> Ingredient | None;

def ingredient_named(called: str) -> Ingredient | None;

def ingredient_problem(name: str, unit: str, price: float, allergens: list[str]) -> str;

def clean_allergens(allergens: list[str]) -> list[str];

def ingredient_info(i: Ingredient) -> IngredientInfo;

def my_recipes -> list[Recipe];

def find_recipe(id: str) -> Recipe | None;

def recipe_named(called: str) -> Recipe | None;

def recipe_problem(name: str, servings: int) -> str;

def clean_steps(steps: list[str]) -> list[str];

def batch_cost(r: Recipe) -> float;

def path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe];

def loop_if_used(r: Recipe, used: Recipe) -> list[str];

def gather_allergens(r: Recipe, via: list[str], found: dict[str, list[AllergenSource]]);

def allergen_trails(r: Recipe) -> list[AllergenTrail];

def allergens_of(r: Recipe) -> list[str];

def users_of(r: Recipe) -> list[UsedIn];

def use_lines(r: Recipe) -> list[UseLine];

def recipe_card(r: Recipe) -> RecipeCard;

def recipe_detail(r: Recipe) -> RecipeDetail;

def amount_text(x: float) -> str;

def my_week -> Week;

def plan_entries(week: Week) -> list[PlanEntry];

def gather_needs(r: Recipe, factor: float, amounts: dict[str, float], found: dict[str, Ingredient]);

def shopping_for(week: Week) -> ShoppingList;
