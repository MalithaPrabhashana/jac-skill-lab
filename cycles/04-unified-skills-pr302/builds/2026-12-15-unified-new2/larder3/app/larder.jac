"""The caller's larder: adding, changing and removing ingredients, each with a unit, a price and allergens."""

import from stdjac { remove }

def clean_allergens(given: list[str]) -> list[str];

def check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> str;

def ingredient_view(i: Ingredient) -> IngredientView;

def:prot list_ingredients -> list[IngredientView];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;
