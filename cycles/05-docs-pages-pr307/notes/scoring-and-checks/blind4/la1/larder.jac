"""The larder's endpoints: a signed-in caller lists, adds, changes and removes their own ingredients."""

import from stdjac { remove }

def check_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> str;

def:prot list_ingredients -> list[IngredientView];

def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;
