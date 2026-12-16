"""The caller's recipes and what each uses, at any depth: cost per serving, allergens, where it is used, no loops."""

import from stdjac { RemoteRejected, jobj, remove }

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

walker UsedIn {
    has start: str,
        seen: set[str] = set(),
        found: list[Recipe] = [];

    can climb with Recipe entry;
}

walker FindPath {
    has target: str,
        came_from: dict[str, str] = {},
        names: dict[str, str] = {},
        reached: bool = False;

    can step with Recipe entry;
}

def recipes -> list[Recipe];

def find_recipe(id: str) -> Recipe;

def recipe_named(called: str) -> Recipe | None;

def path_between(start: Recipe, goal: Recipe) -> list[str];

def used_in(r: Recipe) -> list[RecipeRef];

def batch_cost(r: Recipe) -> float;

def per_serving(r: Recipe) -> float;

def gather_allergens(r: Recipe, trail: list[str], into: dict[str, list[AllergenSource]]);

def allergens_of(r: Recipe) -> list[AllergenView];

def unpriced_in(r: Recipe, into: list[str]);

def ingredient_totals(r: Recipe, batches: float, into: dict[str, float]);

def recipe_card(r: Recipe) -> RecipeCard;

def recipe_detail_of(r: Recipe) -> RecipeDetail;

def check_form(form: RecipeForm) -> str;

def make_recipe(form: RecipeForm) -> Recipe;

def add_use(r: Recipe, kind: str, target_id: str, qty: float);

def recipe_cards -> list[RecipeCard];

def edit_recipe(form: RecipeForm) -> Recipe;

def drop_recipe(id: str);

def take_use(r: Recipe, kind: str, target_id: str);

def use_options_for(r: Recipe) -> UseOptions;

def ingredient_views -> list[IngredientView];

def drop_ingredient(id: str);
