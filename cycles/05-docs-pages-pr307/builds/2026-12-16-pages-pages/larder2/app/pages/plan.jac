"""The week plan: put recipes on days with a number of servings, and see what each day costs."""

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
