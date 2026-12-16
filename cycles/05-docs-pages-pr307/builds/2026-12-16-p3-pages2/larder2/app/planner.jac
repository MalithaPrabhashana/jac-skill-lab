"""The signed-in cook's endpoints for the week: putting recipes on days, and the shopping list the week needs."""

def:prot week_plan -> list[PlanEntry];

def:prot plan_recipe(day: str, recipe_id: str, servings: float) -> Saved;

def:prot unplan(entry_id: str) -> Saved;

def:prot clear_week -> Saved;

def:prot shopping_list -> ShoppingList;
