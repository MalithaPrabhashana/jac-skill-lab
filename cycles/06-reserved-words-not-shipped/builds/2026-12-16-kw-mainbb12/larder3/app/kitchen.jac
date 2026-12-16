"""Larder's graph: ingredients, recipes and what each uses, and the sums worked out over it at any depth."""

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
    has quantity: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has servings: float;
}

node Day {
    has name: str;
}

edge Plans: Day --> Recipe {
    has servings: float;
}

obj AllergenHit {
    has allergen: str,
        ingredient: str,
        via: list[str] = [];
}

walker UsedIn {
    has found: list[UsedInView] = [],
        depth: dict[str, int] = {};

    can climb with Recipe entry;
}

def clean_allergens(given: list[str]) -> list[str];

def ingredient_view(i: Ingredient) -> IngredientView;

def batch_cost(r: Recipe) -> float;

def serving_cost(r: Recipe) -> float;

def allergen_hits(r: Recipe, trail: list[str]) -> list[AllergenHit];

def allergens_of(r: Recipe) -> list[AllergenView];

def loop_through(parent: Recipe, child: Recipe) -> list[str];

def path_down(start: Recipe, goal: Recipe) -> list[Recipe];

def used_in(r: Recipe) -> list[UsedInView];

def uses_of(r: Recipe) -> list[UseView];

def recipe_detail(r: Recipe) -> RecipeDetail;

def recipe_summary(r: Recipe) -> RecipeSummary;

def expand(r: Recipe, servings: float, need: dict[str, float], found: dict[str, Ingredient]);

def shopping_for(plans: list[tuple[Recipe, float]]) -> ShoppingList;
