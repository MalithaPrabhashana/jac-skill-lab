"""The larder's core: each cook's ingredients and recipes, the uses that join them, and what a dish costs and holds.

Everything hangs off the caller's own root, so a cook sees only their own. A recipe uses an
ingredient by a `UsesIngredient` edge (a quantity in the ingredient's unit) and another recipe by a
`UsesRecipe` edge (a quantity in servings of it); a use that would close a loop is refused."""

import from stdjac { RemoteRejected }

glob ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     UNITS: list[str] = ["g", "ml", "piece"];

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

walker UsedIn {
    has seen: set[str] = set(),
        found: list[Recipe] = [];

    can climb with Recipe entry;
}

def refuse(why: str);

def clean_name(name: str) -> str;

def check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> list[str];

def my_ingredients -> list[Ingredient];

def my_recipes -> list[Recipe];

def find_ingredient(id: str) -> Ingredient;

def find_recipe(id: str) -> Recipe;

def ingredient_view(i: Ingredient) -> IngredientView;

def recipe_cost(r: Recipe, memo: dict[str, float]) -> float;

def per_serving(r: Recipe, memo: dict[str, float]) -> float;

def allergen_paths(r: Recipe, memo: dict[str, dict[str, list[str]]]) -> dict[str, list[str]];

def ordered(names: list[str]) -> list[str];

def path_to(start: Recipe, goal: Recipe) -> list[Recipe];

def users_of(r: Recipe) -> list[Recipe];

def expand(r: Recipe, servings: float, into: dict[str, float]);

def carriers(r: Recipe, allergen: str) -> list[list[str]];

def summary(
    r: Recipe, costs: dict[str, float], held: dict[str, dict[str, list[str]]]
) -> RecipeSummary;

def detail(r: Recipe) -> RecipeDetail;

def check_recipe(name: str, servings: int) -> str;

def:prot list_ingredients -> list[IngredientView];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientView;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView;

def:prot delete_ingredient(id: str);

def:prot list_recipes -> list[RecipeSummary];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> RecipeDetail;

def:prot delete_recipe(id: str);

def:prot get_recipe(id: str) -> RecipeDetail;

def:prot set_use(recipe_id: str, kind: str, item_id: str, qty: float) -> RecipeDetail;

def:prot remove_use(recipe_id: str, kind: str, item_id: str) -> RecipeDetail;
