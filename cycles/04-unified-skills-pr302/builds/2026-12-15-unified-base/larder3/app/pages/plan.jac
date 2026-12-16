"""The week plan: recipes put on each day with a number of servings, and what the week's meals cost."""

import from "@jac/runtime" { Link, RemoteError }

glob DAY_NAMES: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

def:pub page -> JsxPage;
