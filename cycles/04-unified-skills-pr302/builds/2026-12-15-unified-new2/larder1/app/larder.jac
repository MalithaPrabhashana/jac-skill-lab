"""The larder's endpoints: the caller's ingredients listed, added, changed and removed."""

import from stdjac { RemoteRejected }

def view_ingredient(i: Ingredient) -> IngredientView;

def ingredient_named(name: str) -> Ingredient | None;

def add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Ingredient;

def:prot list_ingredients -> list[IngredientView];

def:prot create_ingredient(
    name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView;

def:prot delete_ingredient(id: str) -> bool;
