import from "@jac/runtime" { Link, RemoteError, navigate }

glob TABS: list[tuple[str, str]] = [
    ("notes", "Notes"),
    ("map", "Concept Map"),
    ("quiz", "Quiz"),
    ("tutor", "Tutor"),
    ("progress", "Progress"),
];

def:pub page(id: str, tab: str) -> JsxPage;

def Workspace(course: CourseCard, tab: str) -> JsxElement;

def RenameSheet(course: CourseCard, onClose: Callable[[], None]) -> JsxElement;
