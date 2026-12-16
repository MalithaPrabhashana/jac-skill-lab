"""The cook's week: recipes put on days with a number of servings, and the shopping list the week needs."""

def:prot get_plan -> list[PlanItem];

def:prot plan_meal(day: str, recipe_id: str, servings: float) -> Outcome;

def:prot change_meal(id: str, servings: float) -> Outcome;

def:prot remove_meal(id: str) -> Outcome;

def:prot clear_week -> Outcome;

def:prot shopping_list -> ShoppingList;
