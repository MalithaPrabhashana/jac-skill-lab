"""The cook's week: recipes put on days with a number of servings, and the shopping list the week adds up to."""

import from stdjac { remove }

def:prot plan -> list[MealView];

def:prot add_meal(day: str, recipe_id: str, servings: float) -> Outcome;

def:prot change_meal(id: str, servings: float) -> Outcome;

def:prot remove_meal(id: str) -> Outcome;

def:prot clear_week -> Outcome;

def:prot shopping_list -> ShoppingList;

def:prot mark_got(id: str, got: bool) -> Outcome;

def basket -> Basket;

def my_meal(id: str) -> Meal | None;

def cooked(m: Meal) -> Recipe;

def ingredient_names(r: Recipe, into: dict[str, list[str]], dish: str);
