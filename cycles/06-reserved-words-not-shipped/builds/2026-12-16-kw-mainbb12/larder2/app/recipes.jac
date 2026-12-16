"""Recipes and what they use, at any depth: cost per serving, allergens and their sources, used-in, and no loops."""

import from stdjac { RemoteRejected }

obj Trace {
    has allergen: str,
        path: list[str];
}

walker FindPath {
    has target: str,
        seen: set[str] = set(),
        prev: dict[str, str] = {},
        names: dict[str, str] = {},
        found: bool = False;

    can step with Recipe entry;
}

walker UsedIn {
    has start: str,
        seen: set[str] = set(),
        prev: dict[str, str] = {},
        depth: dict[str, int] = {},
        names: dict[str, str] = {},
        order: list[str] = [];

    can step with Recipe entry;
}

def my_recipes -> list[Recipe];

def find_recipe(id: str) -> Recipe | None;

def must_find(id: str) -> Recipe;

def recipe_named(called: str) -> Recipe | None;

def check_recipe(name: str, servings: int) -> str;

def clean_steps(steps: list[str]) -> list[str];

def total_cost(r: Recipe, memo: dict[str, float]) -> float;

def serving_cost(r: Recipe, memo: dict[str, float]) -> float;

def traces(r: Recipe, memo: dict[str, list[Trace]]) -> list[Trace];

def allergens_of(r: Recipe) -> list[str];

def allergen_infos(r: Recipe) -> list[AllergenInfo];

def allergen_ingredients(r: Recipe, allergen: str) -> list[str];

def loop_between(parent: Recipe, child: Recipe) -> list[str];

def used_in_of(r: Recipe) -> list[UsedInView];

def uses_of(r: Recipe) -> list[UseView];

def recipe_summary(r: Recipe) -> RecipeSummary;

def recipe_detail(r: Recipe) -> RecipeDetail;

def make_recipe(name: str, servings: int, steps: list[str]) -> Recipe;

def connect_use(r: Recipe, kind: str, target_id: str, qty: float);

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary;

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str) -> bool;

def:prot use_options(id: str) -> list[UseOption];

def:prot add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail;

def:prot set_use_qty(recipe_id: str, use_id: str, qty: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, use_id: str) -> RecipeDetail;
