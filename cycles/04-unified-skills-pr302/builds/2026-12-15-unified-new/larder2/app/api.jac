"""The server's endpoints for a signed-in cook: their larder of ingredients, their recipes and their week."""

def:prot list_ingredients -> list[IngredientInfo];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;

def:prot list_recipes -> list[RecipeInfo];

def:prot create_recipe(name: str, servings: int, steps: list[str]) -> Outcome;

def:prot update_recipe(id: str, name: str, servings: int, steps: list[str]) -> Outcome;

def:prot delete_recipe(id: str) -> Outcome;

def:prot recipe_detail(id: str) -> RecipeDetail | None;

def:prot put_use(recipe_id: str, kind: str, target_id: str, qty: float) -> Outcome;

def:prot remove_use(recipe_id: str, kind: str, target_id: str) -> Outcome;
