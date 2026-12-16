"""The larder's graph under each cook's root: ingredients, recipes and the uses that join them, and what is read from it."""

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
    has qty: float = 0.0;
}

edge UsesRecipe: Recipe --> Recipe {
    has qty: float = 0.0;
}

node PlanEntry {
    has day: str,
        servings: float = 1.0;
}

edge Cooks: PlanEntry --> Recipe {}

def done(id: str = "", message: str = "") -> Outcome;

def refused(message: str, loop: list[str] = []) -> Outcome;

def same_name(a: str, b: str) -> bool;

def my_ingredients -> list[Ingredient];

def my_recipes -> list[Recipe];

def find_ingredient(id: str) -> Ingredient | None;

def find_recipe(id: str) -> Recipe | None;

def ingredient_called(called: str) -> Ingredient | None;

def recipe_called(called: str) -> Recipe | None;

def ingredient_problem(name: str, unit: str, price: float, allergens: list[str], keep: str) -> str;

def clean_allergens(allergens: list[str]) -> list[str];

def ingredient_info(i: Ingredient) -> IngredientInfo;

obj IngredientUse {
    has link: UsesIngredient,
        item: Ingredient;
}

obj RecipeUse {
    has link: UsesRecipe,
        item: Recipe;
}

obj Tally {
    has qty: dict[str, float] = {},
        items: dict[str, Ingredient] = {};

    def add(i: Ingredient, amount: float);
    def cost -> float;
}

walker LoopFinder {
    has target: str,
        came: dict[str, str] = {},
        names: dict[str, str] = {},
        found: bool = False;

    can step with Recipe entry;
}

walker UsersOf {
    has start: str,
        seen: dict[str, bool] = {},
        found: list[Recipe] = [];

    can step with Recipe entry;
}

def recipe_problem(name: str, servings: int, keep: str) -> str;

def clean_steps(steps: list[str]) -> list[str];

def ingredient_uses(r: Recipe) -> list[IngredientUse];

def recipe_uses(r: Recipe) -> list[RecipeUse];

def loop_through(parent: Recipe, child: Recipe) -> list[str];

def users_of(r: Recipe) -> list[RecipeRef];

def expand(r: Recipe, factor: float, into: Tally, depth: int = 0);

def total_cost(r: Recipe) -> float;

def serving_cost(r: Recipe) -> float;

def allergen_chains(r: Recipe, depth: int = 0) -> dict[str, list[list[str]]];

def allergen_report(r: Recipe) -> list[AllergenInfo];

def recipe_info(r: Recipe) -> RecipeInfo;

def recipe_detail_of(r: Recipe) -> RecipeDetail;

def my_plan -> list[PlanEntry];

def planned_recipe(p: PlanEntry) -> Recipe | None;

def find_entry(id: str) -> PlanEntry | None;

def shop_for(entries: list[PlanEntry]) -> ShoppingList;
