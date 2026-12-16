"""The caller's larder: ingredients, recipes and plan entries as nodes, their uses as edges, and the ingredient endpoints."""

import from stdjac { RemoteRejected, remove }

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

node Recipe {
    has name: str,
        servings: int,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has quantity: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has servings: float;
}

node PlanItem {
    has day: int,
        servings: float;
}

edge Plans: PlanItem --> Recipe {}

def clean_name(name: str) -> str;

def check_ingredient(unit: str, price: float, allergens: list[str]) -> list[str];

def my_ingredients -> list[Ingredient];

def find_ingredient(id: str) -> Ingredient;

def ingredient_named(name: str) -> Ingredient | None;

def ingredient_users(i: Ingredient) -> list[str];

def ingredient_info(i: Ingredient) -> IngredientInfo;

def:prot list_ingredients -> list[IngredientInfo];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> IngredientInfo;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> IngredientInfo;

def:prot delete_ingredient(id: str) -> bool;
