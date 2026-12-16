"""The kitchen's graph: ingredients, recipes, what each recipe uses, and what that costs and contains at any depth."""

glob UNITS: list[str] = ["g", "ml", "piece"],
     ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     DAYS: list[str] = [
         "Monday",
         "Tuesday",
         "Wednesday",
         "Thursday",
         "Friday",
         "Saturday",
         "Sunday",
     ],
     MAX_DEPTH: int = 64;

node Ingredient {
    has name: str,
        unit: str = "g",
        price: float = 0.0,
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
    has qty: float = 0.0;
}

node Day {
    has name: str;
}

node PlanItem {
    has servings: float = 1.0;
}

edge Holds: Day --> PlanItem {}

edge Cooks: PlanItem --> Recipe {}

walker Downstream {
    has found: dict[str, Recipe] = {},
        came_from: dict[str, str] = {};

    can step with Recipe entry;
}

walker Upstream {
    has start: str = "",
        found: dict[str, Recipe] = {},
        leads_to: dict[str, str] = {};

    can step with Recipe entry;
}

def clean_name(raw: str) -> str;
def clean_allergens(given: list[str]) -> list[str];
def find_ingredient(id: str) -> Ingredient | None;
def ingredient_named(name: str) -> Ingredient | None;
def find_recipe(id: str) -> Recipe | None;
def recipe_named(name: str) -> Recipe | None;
def path_between(start: Recipe, goal: Recipe) -> list[Recipe];
def users_of(r: Recipe) -> list[RecipeRef];
def add_amounts(
    r: Recipe, batches: float, into: dict[str, float], seen: dict[str, Ingredient], depth: int = 0
);
def batch_cost(r: Recipe) -> float;
def unpriced_in(r: Recipe) -> list[str];
def allergen_sources(r: Recipe) -> list[AllergenSource];
