"""The week plan: recipes put on days with a number of servings, and what each day and the whole week cost."""

import from "@jac/runtime" { Link, RemoteError }

glob WEEK: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

def:pub page -> JsxPage;
