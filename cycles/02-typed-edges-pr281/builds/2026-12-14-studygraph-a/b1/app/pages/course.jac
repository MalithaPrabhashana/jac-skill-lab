"""A course's page: its name, renaming and deleting it, and its five tabs: notes, concept map, quiz, tutor and progress."""

import from "@jac/runtime" { Link, RemoteError, navigate }

glob TABS: list[list[str]] = [
    ["notes", "Notes"],
    ["map", "Concept Map"],
    ["quiz", "Quiz"],
    ["tutor", "Tutor"],
    ["progress", "Progress"],
];

def:pub page(id: str, tab: str) -> JsxPage;
