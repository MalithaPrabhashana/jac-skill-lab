"""The larder server: each user's ingredients, with their units, prices and allergens, kept under the user's root."""

import from stdjac { remove }

def check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> str;

def view_ingredient(i: Ingredient) -> IngredientView;

def:prot list_ingredients -> list[IngredientView];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;
