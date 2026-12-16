"""What a recipe works out to however deep it goes: its cost, its allergens and their paths, loops, and its ingredients."""

obj Need {
    has ingredient: Ingredient,
        qty: float;
}

def ingredient_uses(r: Recipe) -> list[tuple[Ingredient, float]];

def recipe_uses(r: Recipe) -> list[tuple[Recipe, float]];

def per_serving(r: Recipe, total: float) -> float;

def total_cost(r: Recipe, memo: dict[str, float], stack: set[str]) -> float;

def cost_of(r: Recipe) -> float;

def allergen_paths(r: Recipe, stack: list[str]) -> dict[str, list[list[str]]];

def allergens_of(r: Recipe) -> list[str];

def path_to(start: Recipe, target: Recipe, seen: set[str]) -> list[str];

def loop_if_used(r: Recipe, inner: Recipe) -> list[str];

def users_of(r: Recipe) -> list[tuple[Recipe, list[str]]];

def needs_of(r: Recipe, servings: float, into: dict[str, Need], stack: set[str]);
