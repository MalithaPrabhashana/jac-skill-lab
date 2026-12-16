"""Each user's week: recipes put on days with a number of servings, and the shopping list that week needs."""

import from stdjac { RemoteRejected }

node Week {}

edge Planned: Week --> Recipe {
    has day: int,
        servings: float;
}

obj Need {
    has ingredient: Ingredient,
        quantity: float = 0.0,
        dishes: list[str] = [];
}

def my_week -> Week;

def week_plan(w: Week) -> WeekPlan;

def expand(r: Recipe, batches: float, dish: str, needs: dict[str, Need]);

def:prot get_week -> WeekPlan;

def:prot plan_meal(day: int, recipe_id: str, servings: float) -> WeekPlan;

def:prot unplan_meal(entry_id: str) -> WeekPlan;

def:prot clear_week -> WeekPlan;

def:prot shopping_list -> ShoppingList;
