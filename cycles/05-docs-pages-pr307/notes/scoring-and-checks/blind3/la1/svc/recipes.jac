"""Recipes and what they use, however deep: cost per serving, allergens traced to their source, loops refused."""

import from stdjac { remove }

obj Reach {
    has path: list[str],
        leaves: list[str];
}

walker UsedIn {
    has start: str = "",
        depth: dict[str, int] = {},
        found: list[UsedInView] = [];

    can climb with Recipe entry;
}

def ingredient_qty(r: Recipe, ing: Ingredient) -> float;

def recipe_servings(r: Recipe, sub: Recipe) -> float;

def total_cost(r: Recipe, memo: dict[str, float]) -> float;

def serving_cost(r: Recipe, memo: dict[str, float]) -> float;

def reach(r: Recipe, memo: dict[str, dict[str, Reach]]) -> dict[str, Reach];

def allergens_of(r: Recipe, memo: dict[str, dict[str, Reach]]) -> list[str];

def trace_allergens(r: Recipe) -> list[AllergenTrace];

def path_between(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe];

def loop_if_used(parent: Recipe, child: Recipe) -> list[str];

def used_in(r: Recipe) -> list[UsedInView];

def summary(
    r: Recipe, costs: dict[str, float], found: dict[str, dict[str, Reach]]
) -> RecipeSummary;

def detail(r: Recipe) -> RecipeDetail;

def check_recipe(data: RecipeInput, id: str) -> str;

def clean_steps(steps: list[str]) -> list[str];

def:prot list_recipes -> list[RecipeSummary];

def:prot get_recipe(id: str) -> RecipeDetail | None;

def:prot save_recipe(id: str, data: RecipeInput) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome;

def:prot use_choices -> list[Choice];
