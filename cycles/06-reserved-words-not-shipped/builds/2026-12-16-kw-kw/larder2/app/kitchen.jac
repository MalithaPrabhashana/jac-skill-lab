"""The larder's graph: ingredients, recipes that use them and each other, and what a dish costs and contains."""

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

def tidy(text: str) -> str;

def same_name(a: str, b: str) -> bool;

def ingredient_problem(name: str, unit: str, price: float, allergens: list[str]) -> str;

def sorted_allergens(allergens: list[str]) -> list[str];

def ingredient_info(i: Ingredient, used_by: list[str]) -> IngredientInfo;

node Recipe {
    has name: str,
        servings: int,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has qty: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has servings: float;
}

walker FindWay {
    has goal: str,
        back: dict[str, str] = {},
        names: dict[str, str] = {},
        reached: bool = False;

    can step with Recipe entry;
}

walker UsedIn {
    has start: str,
        seen: set[str] = set(),
        found: list[Recipe] = [];

    can climb with Recipe entry;
}

def recipe_problem(name: str, servings: int, steps: list[str]) -> str;

def clean_steps(steps: list[str]) -> list[str];

def loop_path(parent: Recipe, child: Recipe) -> list[str];

def ingredient_uses(r: Recipe) -> list[UsesIngredient];

def recipe_uses(r: Recipe) -> list[UsesRecipe];

def ingredient_of(e: UsesIngredient) -> Ingredient;

def recipe_of(e: UsesRecipe) -> Recipe;

def batch_cost(r: Recipe, memo: dict[str, float]) -> float;

def serving_cost(r: Recipe, memo: dict[str, float]) -> float;

def allergens_in(r: Recipe, memo: dict[str, list[str]]) -> list[str];

def allergen_paths(r: Recipe, allergen: str, memo: dict[str, list[str]]) -> list[list[str]];

def allergen_trails(r: Recipe) -> list[AllergenTrail];

def users_of(r: Recipe) -> list[RecipeLink];

def recipe_card(r: Recipe) -> RecipeCard;

def recipe_detail(r: Recipe) -> RecipeDetail;

node Week {}

edge Planned: Week --> Recipe {
    has day: int,
        servings: float;
}

def planned_of(e: Planned) -> Recipe;

def plan_entry(e: Planned) -> PlanEntry;

def need(
    r: Recipe,
    batches: float,
    dish: str,
    into: dict[str, float],
    found: dict[str, Ingredient],
    dishes: dict[str, list[str]],
    depth: int,
);

def shop(plans: list[Planned]) -> ShoppingList;
