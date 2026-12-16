import from "@jac/runtime" { Link, RemoteError }

glob TABS: list[tuple[str, str, str]] = [
    ("notes", "notes", "Notes"),
    ("map", "map", "Concept Map"),
    ("quiz", "quiz", "Quiz"),
    ("tutor", "tutor", "Tutor"),
    ("progress", "progress", "Progress"),
];

def:pub page(id: str, tab: str) -> JsxPage;

def:pub CoursePage(id: str, tab: str) -> JsxElement;
