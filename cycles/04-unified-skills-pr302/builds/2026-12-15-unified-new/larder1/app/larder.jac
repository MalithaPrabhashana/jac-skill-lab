"""The larder: each cook's own ingredients, with a unit, a price per unit and the allergens they contain."""

import from stdjac { RemoteRejected }

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

obj IngredientInfo {
    has id: str,
        name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

def info_of(i: Ingredient) -> IngredientInfo;

def own_ingredient(id: str) -> Ingredient;

def find_ingredient(called: str) -> Ingredient | None;

def checked_name(name: str, what: str) -> str;

def checked_fields(unit: str, price: float, allergens: list[str]) -> list[str];

def:prot list_ingredients -> list[IngredientInfo];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientInfo;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo;
