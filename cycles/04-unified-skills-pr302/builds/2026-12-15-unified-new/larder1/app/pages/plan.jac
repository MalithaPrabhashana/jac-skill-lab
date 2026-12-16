"""The week plan page: recipes on the days of the week, each with a number of servings, and what the week costs."""

import from "@jac/runtime" { Link, RemoteError }

def DayCard(
    day: PlanDay,
    recipes: list[RecipeSummary],
    onAdd: Callable[[int, str, int], any],
    onChange: Callable[[PlanItem, int, int], any],
    onRemove: Callable[[PlanItem], any],
) -> JsxElement;

def:pub page -> JsxPage;
