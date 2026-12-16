"""The kept graph of each cook: ingredients, recipes, what each recipe uses, and the week plan.

Everything hangs off the signed-in cook's own root, so a cook only ever reaches their own nodes."""

import from stdjac { remove }

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str];
}

node Recipe {
    has name: str,
        servings: int,
        steps: list[str];
}

node PlanEntry {
    has day: str,
        servings: float;
}

edge UsesIngredient: Recipe --> Ingredient {
    has quantity: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has servings: float;
}

edge Planned: PlanEntry --> Recipe {}

def done(id: str = "") -> Outcome;

def refused(why: str) -> Outcome;

def clean_name(text: str) -> str;

def find_ingredient(id: str) -> Ingredient | None;

def ingredient_named(called: str) -> Ingredient | None;

def check_ingredient(name: str, unit: str, price: float, allergens: list[str], own_id: str) -> str;

def ingredient_view(i: Ingredient) -> IngredientView;

def:prot list_ingredients -> list[IngredientView];

def:prot add_ingredient(name: str, unit: str, price: float, allergens: list[str]) -> Outcome;

def:prot update_ingredient(
    id: str, name: str, unit: str, price: float, allergens: list[str]
) -> Outcome;

def:prot delete_ingredient(id: str) -> Outcome;
