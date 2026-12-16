"""The caller's larder: ingredients, each with a unit, a price per unit and the allergens it holds."""

import from stdjac { RemoteRejected }

def clean_allergens(given: list[str]) -> list[str];

def check_ingredient(name: str, unit: str, price: float) -> str;

def my_ingredients -> list[Ingredient];

def find_ingredient(id: str) -> Ingredient | None;

def ingredient_named(called: str) -> Ingredient | None;

def ingredient_view(i: Ingredient) -> IngredientView;

def make_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Ingredient;

def:prot list_ingredients -> list[IngredientView];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientView;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientView;

def:prot delete_ingredient(id: str) -> bool;
