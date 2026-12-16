"""The cook's graph: ingredients and recipes under their root, and what a recipe works out to however deep it goes."""

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

def ingredient_problem(name: str, unit: str, price: float, allergens: list[str]) -> str;

def ingredient_named(name: str, except_id: str = "") -> Ingredient | None;

def my_ingredient(id: str) -> Ingredient | None;

def view_ingredient(i: Ingredient) -> IngredientView;

node Recipe {
    has name: str,
        servings: int,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has quantity: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has servings: float;
}

node Meal {
    has day: str,
        servings: float;
}

edge Cooks: Meal --> Recipe {}

node Basket {
    has got: list[str] = [];
}

walker UsedIn {
    has seen: set[str] = set(),
        found: list[UsedInView] = [],
        start: str = "";

    can at_recipe with Recipe entry;
}

def recipe_problem(name: str, servings: int, steps: list[str]) -> str;

def recipe_named(name: str, except_id: str = "") -> Recipe | None;

def my_recipe(id: str) -> Recipe | None;

def loop_through(user: Recipe, used: Recipe) -> list[str];

def path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe];

def total_cost(r: Recipe) -> float;

def serving_cost(r: Recipe) -> float;

def allergen_paths(r: Recipe) -> list[list[str]];

def allergens_of(r: Recipe) -> list[str];

def allergen_sources(r: Recipe) -> list[AllergenSource];

def used_in(r: Recipe) -> list[UsedInView];

def add_ingredients(r: Recipe, batches: float, totals: dict[str, float]);

def view_uses(r: Recipe) -> list[UseView];

def summarize(r: Recipe) -> RecipeSummary;

def detail(r: Recipe) -> RecipeDetail;
