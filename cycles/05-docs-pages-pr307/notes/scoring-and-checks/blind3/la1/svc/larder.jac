"""The cook's larder: the ingredients they keep, each with its unit, its price per unit and its allergens."""

import from stdjac { remove }

def ingredient_view(i: Ingredient) -> IngredientView;

def check_ingredient(data: IngredientInput, id: str) -> str;

def make_ingredient(data: IngredientInput) -> Ingredient;

def:prot list_ingredients -> list[IngredientView];

def:prot save_ingredient(id: str, data: IngredientInput) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;
