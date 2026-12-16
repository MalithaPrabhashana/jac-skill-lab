"""The caller's week: recipes put on days with a number of servings, and the shopping list the week needs."""

import from stdjac { RemoteRejected, jobj, remove }

node PlanItem {
    has day: str,
        servings: int = 1;
}

edge Plans: PlanItem --> Recipe {}

def planned -> list[PlanItem];

def find_plan_item(id: str) -> PlanItem;

def check_servings(servings: int) -> int;

def plan_meal(day: str, recipe_id: str, servings: int) -> PlanItem;

def resize_meal(id: str, servings: int);

def unplan_meal(id: str);

def clear_plan;

def unplan_recipe(r: Recipe);

def shopping_for(items: list[PlanItem]) -> ShoppingList;

def week_view -> WeekView;
