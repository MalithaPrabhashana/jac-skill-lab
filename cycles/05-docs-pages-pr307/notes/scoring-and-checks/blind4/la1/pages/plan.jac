"""The week plan: recipes on days with servings, and the shopping list every planned meal adds up to."""

import from "@jac/runtime" { Link, RemoteError }

def Meal(item: PlanItem, onServings: any, onRemove: any) -> JsxElement;

def:pub page -> JsxPage;
