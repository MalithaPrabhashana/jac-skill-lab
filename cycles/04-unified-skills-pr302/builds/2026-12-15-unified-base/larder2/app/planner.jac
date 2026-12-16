"""The week plan: recipes put on days with a number of servings, and the shopping list that expands them to ingredients."""

import from stdjac { RemoteRejected, remove }

def my_plan -> list[PlanItem];

def plan_recipe(p: PlanItem) -> Recipe | None;

def check_day(day: int) -> int;

def check_plan_servings(servings: float) -> float;

def week -> WeekPlan;

def:prot get_plan -> WeekPlan;

def:prot add_to_plan(day: int, recipe_id: str, servings: float) -> WeekPlan;

def:prot update_plan_item(id: str, servings: float) -> WeekPlan;

def:prot remove_from_plan(id: str) -> WeekPlan;

def:prot clear_plan -> WeekPlan;
