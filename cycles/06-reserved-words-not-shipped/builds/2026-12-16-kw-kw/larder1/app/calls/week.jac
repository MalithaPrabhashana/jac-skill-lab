"""The week plan's endpoints: a signed-in caller's meals by day, and the shopping list they add up to."""

def:prot week_plan -> WeekView;

def:prot plan_recipe(day: str, recipe_id: str, servings: int) -> WeekView;

def:prot set_plan_servings(id: str, servings: int) -> WeekView;

def:prot unplan(id: str) -> WeekView;

def:prot clear_week -> WeekView;
