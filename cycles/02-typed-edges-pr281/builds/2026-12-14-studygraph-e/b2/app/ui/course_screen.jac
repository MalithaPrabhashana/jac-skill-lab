"""One course's screen: its header and the Notes, Concept Map, Quiz, Tutor and Progress tabs."""

import from "@jac/runtime" { Link, navigate }

glob TABS: list[list[str]] = [
    ["notes", "Notes"],
    ["map", "Concept Map"],
    ["quiz", "Quiz"],
    ["tutor", "Tutor"],
    ["progress", "Progress"],
];

def:pub CourseScreen(course_id: str, tab: str, onChanged: Callable[[], any]) -> JsxElement;
