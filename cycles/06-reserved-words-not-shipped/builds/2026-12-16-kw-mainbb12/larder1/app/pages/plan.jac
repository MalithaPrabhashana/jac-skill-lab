"""The week plan: recipes put on days of the week, each with a number of servings, and what the week costs."""

import from "@jac/runtime" { Link, RemoteError }

def MealCard(
    m: PlanItem,
    onServings: Callable[[PlanItem, int], Coroutine[any, any, None]],
    onRemove: Callable[[PlanItem], Coroutine[any, any, None]],
) -> JsxElement;

def DayCard(
    d: str,
    meals: list[PlanItem],
    onServings: Callable[[PlanItem, int], Coroutine[any, any, None]],
    onRemove: Callable[[PlanItem], Coroutine[any, any, None]],
) -> JsxElement;

def:pub page -> JsxPage;
