"""The week plan page: recipes put on each day with their servings, and what the week costs."""

import from "@jac/runtime" { Link, RemoteError }

glob WEEK: list[str] = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
     DAY_NAMES: dict[str, str] = {
         "Mon": "Monday",
         "Tue": "Tuesday",
         "Wed": "Wednesday",
         "Thu": "Thursday",
         "Fri": "Friday",
         "Sat": "Saturday",
         "Sun": "Sunday",
     };

def:pub page -> JsxPage;
