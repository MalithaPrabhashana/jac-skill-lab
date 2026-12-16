"""The larder's endpoints: each signed-in cook lists, adds, changes and removes their own ingredients."""

import from stdjac { remove }

def info_of(ing: Ingredient) -> IngredientInfo;
def:prot list_ingredients -> list[IngredientInfo];
def:prot save_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;
def:prot delete_ingredient(id: str) -> Outcome;
