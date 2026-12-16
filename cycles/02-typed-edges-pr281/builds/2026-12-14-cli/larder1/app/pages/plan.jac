"""The week plan: recipes put on days of the week, each with a number of servings, and what the week costs."""

import from "@jac/runtime" { Link, RemoteError }

glob DAYS: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

def:pub page -> JsxPage;
