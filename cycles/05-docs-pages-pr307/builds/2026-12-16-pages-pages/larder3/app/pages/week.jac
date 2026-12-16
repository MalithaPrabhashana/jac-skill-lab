"""The week plan page: put recipes on days with a number of servings, change or remove them, and see the week's cost."""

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
