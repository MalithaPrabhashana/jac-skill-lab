"""The week plan page: recipes on each day with their servings, what each day costs, and a form to plan more."""

import from "@jac/runtime" { Link, RemoteError }

def PlanLine(item: PlanEntry, onSave: any, onRemove: any) -> JsxElement;

def:pub page -> JsxPage;
