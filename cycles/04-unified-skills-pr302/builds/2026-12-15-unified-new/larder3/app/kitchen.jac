"""Each cook's larder as a graph: ingredients, recipes that use ingredients and other recipes, and the week's plan."""

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

node Recipe {
    has name: str,
        servings: int,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has quantity: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has quantity: float;
}

node PlanEntry {
    has day: str,
        servings: float;
}

edge Plans: PlanEntry --> Recipe {}

def clean_allergens(given: list[str]) -> list[str];

def ingredient_problem(name: str, unit: str, price: float) -> str;

def my_ingredients -> list[Ingredient];

def my_ingredient(id: str) -> Ingredient | None;

def ingredient_named(called: str, skip_id: str = "") -> Ingredient | None;

def ingredient_info(i: Ingredient) -> IngredientInfo;

def ingredient_of(use: UsesIngredient) -> Ingredient;

def recipe_of(use: UsesRecipe) -> Recipe;

def recipe_problem(name: str, servings: int) -> str;

def my_recipes -> list[Recipe];

def my_recipe(id: str) -> Recipe | None;

def recipe_named(called: str, skip_id: str = "") -> Recipe | None;

def loop_path(parent: Recipe, child: Recipe) -> list[str];

def total_cost(r: Recipe, memo: dict[str, float]) -> float;

def cost_per_serving(r: Recipe, memo: dict[str, float]) -> float;

def allergen_sources(r: Recipe, memo: dict[str, list[AllergenSource]]) -> list[AllergenSource];

def allergens_of(sources: list[AllergenSource]) -> list[str];

def used_in(r: Recipe) -> list[UsedInEntry];

def expand(r: Recipe, batches: float, need: dict[str, float]);

def use_lines(r: Recipe, memo: dict[str, float]) -> list[UseLine];

def recipe_summary(r: Recipe) -> RecipeSummary;

def recipe_detail(r: Recipe) -> RecipeDetail;
