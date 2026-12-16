"""A course: its header with rename and delete, and the tabs Notes, Concept Map, Quiz, Tutor and Progress."""

import from "@jac/runtime" { Link, navigate }

glob TABS: list[list[str]] = [
    ["notes", "Notes"],
    ["map", "Concept Map"],
    ["quiz", "Quiz"],
    ["tutor", "Tutor"],
    ["progress", "Progress"],
];

def:pub page(*rest: str) -> JsxPage;
