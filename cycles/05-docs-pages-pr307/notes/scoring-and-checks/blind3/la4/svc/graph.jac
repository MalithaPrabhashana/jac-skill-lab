"""The larder's graph under each user's root: ingredients, recipes, the uses joining them, the week's days, and lookups."""

import from stdjac { RemoteRejected, jobj }

node Ingredient {
    has name: str,
        unit: str,
        price: float,
        allergens: list[str] = [];
}

node Recipe {
    has name: str,
        servings: int = 1,
        steps: list[str] = [];
}

edge UsesIngredient: Recipe --> Ingredient {
    has qty: float;
}

edge UsesRecipe: Recipe --> Recipe {
    has servings: float;
}

node Day {
    has name: str;
}

edge Planned: Day --> Recipe {
    has servings: float;
}

obj PlannedUse {
    has link: Planned,
        item: Recipe;
}

obj IngredientUse {
    has link: UsesIngredient,
        item: Ingredient;
}

obj RecipeUse {
    has link: UsesRecipe,
        item: Recipe;
}

obj Need {
    has item: Ingredient,
        qty: float;
}

def my_ingredient(id: str) -> Ingredient;

def my_recipe(id: str) -> Recipe;

def is_ingredient(id: str) -> bool;

def is_recipe(id: str) -> bool;

def clean_name(text: str, what: str) -> str;

def day_node(called: str) -> Day;

def planned_uses(d: Day) -> list[PlannedUse];
