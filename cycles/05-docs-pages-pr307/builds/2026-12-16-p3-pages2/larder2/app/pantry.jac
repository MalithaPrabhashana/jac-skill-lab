"""The signed-in cook's endpoints for the larder: listing, adding, changing and removing ingredients."""

import from stdjac { remove }

def:prot list_ingredients -> list[IngredientInfo];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Saved;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Saved;

def:prot delete_ingredient(id: str) -> Saved;
