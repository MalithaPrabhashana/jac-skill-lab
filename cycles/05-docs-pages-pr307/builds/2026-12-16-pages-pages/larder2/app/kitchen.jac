"""Each cook's larder and recipes, kept under their own root: ingredients, recipes and what each uses."""

import from stdjac { remove }

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     UNITS: list[str] = ["g", "ml", "piece"];

node Food {
    has name: str;

    def cost_for(qty: float) -> float;
    def unit_word -> str;
    def contains -> list[str];
}

node Ingredient(Food) {
    has unit: str = "g",
        price: float = 0.0,
        allergens: list[str] = [];

    override def cost_for(qty: float) -> float;
    override def unit_word -> str;
    override def contains -> list[str];
}

node Recipe(Food) {
    has servings: int = 1,
        steps: list[str] = [];

    override def cost_for(qty: float) -> float;
    override def unit_word -> str;
    def total_cost -> float;
    def per_serving -> float;
    def trails -> list[Trail];
    override def contains -> list[str];
}

obj Trail {
    has allergen: str,
        path: list[str];
}

walker UsedIn {
    has start: str,
        seen: set[str] = set(),
        found: list[Recipe] = [];

    can climb with Recipe entry;
}

walker LoopFinder {
    has goal: str,
        came: dict[str, str] = {},
        names: dict[str, str] = {},
        path: list[str] = [];

    can step with Recipe entry;
}

edge Uses: Recipe --> Food {
    has qty: float = 1.0;
}

def clean_allergens(given: list[str]) -> list[str];

def my_ingredients -> list[Ingredient];

def find_ingredient(id: str) -> Ingredient | None;

def ingredient_named(name: str) -> Ingredient | None;

def ingredient_info(i: Ingredient) -> IngredientInfo;

def check_ingredient(name: str, unit: str, price: float) -> str;

def:prot list_ingredients -> list[IngredientInfo];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Saved;

def:prot delete_ingredient(id: str) -> Saved;

def my_recipes -> list[Recipe];

def find_recipe(id: str) -> Recipe | None;

def recipe_named(name: str) -> Recipe | None;

def find_food(id: str) -> Food | None;

def clean_steps(steps: list[str]) -> list[str];

def check_recipe(name: str, servings: int) -> str;

def recipe_summary(r: Recipe) -> RecipeSummary;

def loop_through(parent: Recipe, child: Recipe) -> list[str];

def used_in(r: Recipe) -> list[UsedInInfo];

def recipe_detail(r: Recipe) -> RecipeDetail;

def:prot list_recipes -> list[RecipeSummary];

def:prot get_recipe(id: str) -> RecipeDetail | None;

def:prot save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Saved;

def:prot delete_recipe(id: str) -> Saved;

def:prot set_use(recipe_id: str, item_id: str, qty: float) -> Saved;

def:prot remove_use(recipe_id: str, item_id: str) -> Saved;
