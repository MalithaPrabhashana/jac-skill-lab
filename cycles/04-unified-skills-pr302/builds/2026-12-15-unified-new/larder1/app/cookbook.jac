"""The cookbook: recipes that use ingredients and other recipes, with their cost, allergens and where they are used.

A recipe uses an ingredient by a `UsesIngredient` edge, whose quantity is in the ingredient's unit, and another
recipe by a `UsesRecipe` edge, whose quantity is in servings of it. A use that would make a recipe contain
itself, at any depth, is refused with the loop it would make."""

import from stdjac { RemoteRejected }

node Recipe {
    has name: str,
        servings: int = 1,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has qty: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has qty: float;
}

walker PathFinder {
    has goal: str,
        parent: dict[str, str] = {},
        names: dict[str, str] = {},
        found: bool = False;

    can step with Recipe entry;
}

walker UsedIn {
    has depth: dict[str, int] = {},
        order: list[Recipe] = [];

    can step with Recipe entry;
}

obj RecipeRef {
    has id: str,
        name: str,
        direct: bool = True;
}

obj UseLine {
    has kind: str,
        id: str,
        name: str,
        qty: float,
        unit: str,
        cost: float,
        allergens: list[str] = [];
}

obj ViaRecipe {
    has id: str,
        name: str,
        path: str;
}

obj AllergenSource {
    has allergen: str,
        ingredients: list[str] = [],
        recipes: list[ViaRecipe] = [];
}

obj RecipeSummary {
    has id: str,
        name: str,
        servings: int,
        cost_per_serving: float,
        allergens: list[str] = [],
        uses: int = 0;
}

obj RecipeDetail {
    has id: str,
        name: str,
        servings: int,
        steps: list[str] = [],
        uses: list[UseLine] = [],
        total_cost: float = 0.0,
        cost_per_serving: float = 0.0,
        allergens: list[AllergenSource] = [],
        used_in: list[RecipeRef] = [];
}

obj UseOption {
    has kind: str,
        id: str,
        name: str,
        unit: str;
}

def own_recipe(id: str) -> Recipe;

def find_recipe(called: str) -> Recipe | None;

def recipe_cost(r: Recipe, memo: dict[str, float]) -> float;

def deep_allergens(r: Recipe, memo: dict[str, dict[str, list[str]]]) -> dict[str, list[str]];

def loop_through(user: Recipe, used: Recipe) -> list[str];

def checked_qty(qty: float) -> float;

def checked_servings(servings: int) -> int;

def summary_of(r: Recipe) -> RecipeSummary;

def detail_of(r: Recipe) -> RecipeDetail;

def used_in_of(r: Recipe) -> list[RecipeRef];

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> RecipeSummary;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str) -> bool;

def:prot recipe_detail(id: str) -> RecipeDetail;

def:prot use_options -> list[UseOption];

def:prot set_use(recipe_id: str, kind: str, target_id: str, qty: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> RecipeDetail;

def:prot delete_ingredient(id: str) -> bool;
