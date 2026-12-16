"""The larder's endpoints: each signed-in user's ingredients, with their unit, price per unit and allergens."""

import from stdjac { RemoteRejected }

def ingredient_view(i: Ingredient) -> IngredientView;

def checked_fields(name: str, unit: str, price: float, allergens: list[str], keep: str) -> str;

def:prot list_ingredients -> list[IngredientView];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientView;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView;

def:prot delete_ingredient(id: str);
