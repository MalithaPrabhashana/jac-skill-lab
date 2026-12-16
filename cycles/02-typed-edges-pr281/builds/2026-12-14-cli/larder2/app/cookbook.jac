"""The cookbook: each cook's ingredients and recipes, kept under their own root, with costs and allergens."""

import from stdjac { remove }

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
    has qty: float = 1.0;
}

walker LoopFinder {
    has goal: str,
        came_from: dict[str, str] = {},
        names: dict[str, str] = {},
        found: bool = False;

    can step with Recipe entry;
}

walker UsedInFinder {
    has depth: dict[str, int] = {},
        via: dict[str, list[str]] = {},
        found: list[UsedInRow] = [];

    can step with Recipe entry;
}

walker IngredientGatherer {
    has seen: set[str] = set(),
        names: list[str] = [];

    can gather with Recipe entry;
}

def every_ingredient(r: Recipe) -> list[str];

def own_ingredient(id: str) -> Ingredient | None;

def ingredient_row(i: Ingredient) -> IngredientRow;

def clean_allergens(given: list[str]) -> list[str];

def own_recipe(id: str) -> Recipe | None;

def loop_through(r: Recipe, sub: Recipe) -> list[str];

def batch_cost(r: Recipe, memo: dict[str, float]) -> float;

def serving_cost(r: Recipe, memo: dict[str, float]) -> float;

def allergen_map(r: Recipe, memo: dict[str, dict[str, list[str]]]) -> dict[str, list[str]];

def recipe_row(
    r: Recipe, costs: dict[str, float], seen: dict[str, dict[str, list[str]]]
) -> RecipeRow;

def find_use(r: Recipe, use_id: str) -> UsesIngredient | UsesRecipe | None;

def:prot ingredients -> list[IngredientRow];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;

def:prot recipes -> list[RecipeRow];

def:prot recipe(id: str) -> RecipeDetail | None;

def:prot save_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot add_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome;

def:prot update_use(recipe_id: str, use_id: str, qty: float) -> Outcome;

def:prot remove_use(recipe_id: str, use_id: str) -> Outcome;
