"""The caller's larder: ingredients with a unit, a price per unit and allergens, checked as they are saved."""

import from stdjac { RemoteRejected, jobj }

node Ingredient {
    has name: str,
        unit: str = "g",
        price: float = 0.0,
        allergens: list[str] = [];
}

def clean_name(text: str) -> str;

def check_unit(unit: str) -> str;

def check_allergens(given: list[str]) -> list[str];

def ingredients -> list[Ingredient];

def find_ingredient(id: str) -> Ingredient;

def ingredient_named(called: str) -> Ingredient | None;

def ingredient_view(i: Ingredient) -> IngredientView;

def add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Ingredient;

def edit_ingredient(form: IngredientForm) -> Ingredient;
