"""The week page: recipes on each day with their servings, and the shopping list the whole week needs."""

import from "@jac/runtime" { Link, RemoteError }

obj DayPlan {
    has day: str,
        meals: list[PlanEntry];
}

def:pub page -> JsxPage;
