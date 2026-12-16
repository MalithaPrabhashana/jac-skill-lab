"""The workspace: a sidebar of the student's courses, and the open course's tabs for notes, map, quiz, tutor and progress."""

import from "@jac/runtime" { RemoteError }

glob TABS: list[list[str]] = [
    ["notes", "Notes"],
    ["map", "Concept Map"],
    ["quiz", "Quiz"],
    ["tutor", "Tutor"],
    ["progress", "Progress"],
];

def read_hash -> list[str];

def Shell(user: str, onLogout: any) -> JsxElement;
