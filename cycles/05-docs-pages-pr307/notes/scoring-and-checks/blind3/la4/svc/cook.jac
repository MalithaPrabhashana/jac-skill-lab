"""What a recipe comes to however deep it goes: its ingredients in total, cost, allergens and their paths, loops, users."""

walker FindPath {
    has goal: str,
        parents: dict[str, str] = {},
        names: dict[str, str] = {},
        found: bool = False;

    can step with Recipe entry;
}

walker UsedBy {
    has start: str,
        parents: dict[str, str] = {},
        names: dict[str, str] = {},
        order: list[str] = [];

    can step with Recipe entry;
}

def ingredient_uses(r: Recipe) -> list[IngredientUse];

def recipe_uses(r: Recipe) -> list[RecipeUse];

def expand_into(r: Recipe, batches: float, into: dict[str, Need], depth: int = 0);

def expand(r: Recipe, batches: float = 1.0) -> list[Need];

def batch_cost(r: Recipe) -> float;

def serving_cost(r: Recipe) -> float;

def deep_allergens(r: Recipe) -> list[str];

def collect_paths(
    top: Recipe, at: Recipe, chain: list[str], found: dict[str, list[AllergenPath]], depth: int
);

def allergen_paths(r: Recipe) -> list[AllergenView];

def loop_through(user: Recipe, used: Recipe) -> list[str];

def users_of(r: Recipe) -> list[UsedInView];

def recipes_using(i: Ingredient) -> list[Recipe];
