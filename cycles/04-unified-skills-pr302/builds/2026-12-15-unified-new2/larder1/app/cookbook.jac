"""The cookbook's endpoints: recipes, what each uses, and what that costs and brings in however deep it goes."""

import from stdjac { RemoteRejected }

walker UsedIn {
    has depth: dict[str, int] = {},
        order: list[Recipe] = [];

    can climb with Recipe entry;
}

def recipe_named(name: str) -> Recipe | None;

def clean_servings(servings: int) -> int;

def clean_steps(steps: list[str]) -> list[str];

def total_cost(r: Recipe) -> float;

def allergens_of(r: Recipe) -> list[str];

def chains(r: Recipe, allergen: str) -> list[list[str]];

def loop_path(start: Recipe, goal: Recipe) -> list[Recipe];

def used_in(r: Recipe) -> list[RecipeLink];

def summary(r: Recipe) -> RecipeSummary;

def detail(r: Recipe) -> RecipeDetail;

def add_recipe(name: str, servings: int, steps: list[str]) -> Recipe;

def use_ingredient(r: Recipe, i: Ingredient, qty: float);

def use_recipe(r: Recipe, sub: Recipe, qty: float);

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary;

def:prot recipe_detail(id: str) -> RecipeDetail;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str) -> bool;

def:prot set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail;
