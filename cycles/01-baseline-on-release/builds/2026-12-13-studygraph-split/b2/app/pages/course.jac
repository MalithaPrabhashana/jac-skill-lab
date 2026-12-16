import from "@jac/runtime" { Link, navigate }

glob TABS: list[list[str]] = [
    ["notes", "Notes", "notes"],
    ["map", "Concept Map", "graph"],
    ["quiz", "Quiz", "quiz"],
    ["tutor", "Tutor", "chat"],
    ["progress", "Progress", "chart"],
];

def:pub page(id: str, tab: str) -> JsxPage;
