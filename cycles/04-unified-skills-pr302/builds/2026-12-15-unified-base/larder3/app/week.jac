"""The week plan and its shopping list: recipes put on days with a number of servings, and everything they need.

A `Meal` hangs off the cook's root and leads to its recipe by a `Cooks` edge. The shopping list
expands each meal's recipe, used recipes and all, scaled to the meal's servings, and adds the
quantities up per ingredient."""

import from stdjac { RemoteRejected }

glob DAYS: int = 7;

node Meal {
    has day: int,
        servings: int = 1;
}

edge Cooks: Meal --> Recipe {}

node Basket {
    has got: list[str] = [];
}

def my_meals -> list[Meal];

def find_meal(id: str) -> Meal;

def meal_recipe(m: Meal) -> Recipe | None;

def check_meal(day: int, servings: int);

def:prot get_plan -> list[MealView];

def:prot add_meal(day: int, recipe_id: str, servings: int) -> list[MealView];

def:prot update_meal(id: str, servings: int) -> list[MealView];

def:prot remove_meal(id: str) -> list[MealView];

def:prot clear_plan -> list[MealView];

def my_basket -> Basket;

def:prot shopping_list -> ShoppingList;

def:prot mark_got(ingredient_id: str, got: bool) -> ShoppingList;
