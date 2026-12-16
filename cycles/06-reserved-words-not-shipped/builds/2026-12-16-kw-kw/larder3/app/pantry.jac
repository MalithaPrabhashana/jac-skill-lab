"""Each cook's graph: ingredients, recipes and what each uses, with the cost, allergens and loops worked out."""

import from stdjac { RemoteRejected }

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

def ingredients -> list[Ingredient];

def find_ingredient(id: str) -> Ingredient;

def ingredient_named(name: str) -> Ingredient | None;

def clean_name(name: str, what: str) -> str;

def check_ingredient(name: str, unit: str, price: float, allergens: list[str], id: str) -> str;

def ordered_allergens(found: list[str]) -> list[str];

node Recipe {
    has name: str,
        servings: int,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has qty: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has qty: float;
}

walker UsersOf {
    has seen: set[str] = set(),
        found: list[Recipe] = [],
        via: dict[str, str] = {};

    can climb with Recipe entry;
}

def recipes -> list[Recipe];

def find_recipe(id: str) -> Recipe;

def check_recipe(name: str, servings: int, id: str) -> str;

def clean_steps(steps: list[str]) -> list[str];

def check_qty(qty: float) -> float;

def path_down(start: Recipe, goal: Recipe, seen: set[str]) -> list[Recipe];

def loop_if_used(r: Recipe, sub: Recipe) -> list[str];

def ingredient_qty(r: Recipe, i: Ingredient) -> float;

def recipe_qty(r: Recipe, s: Recipe) -> float;

def total_cost(r: Recipe, stack: set[str]) -> float;

def serving_cost(r: Recipe) -> float;

def allergen_paths(r: Recipe, path: list[str], stack: set[str], into: dict[str, list[list[str]]]);

def allergens_of(r: Recipe) -> list[str];

def users_of(r: Recipe) -> UsersOf;

node Day {
    has index: int;
}

edge Planned: Day --> Recipe {
    has servings: float;
}

def week -> list[Day];

def expand(r: Recipe, servings: float, stack: set[str], into: dict[str, float]);
