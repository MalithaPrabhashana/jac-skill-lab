"""The week plan: recipes put on each day with a number of servings, what each day costs, and the week's total."""

import from "@jac/runtime" { Link, RemoteError }

def PlannedRow(e: PlanEntry, onServings: any, onRemove: any) -> JsxElement;

def AddToDay(day: str, recipes: list[RecipeSummary], onAdd: any) -> JsxElement;

def:pub page -> JsxPage;
