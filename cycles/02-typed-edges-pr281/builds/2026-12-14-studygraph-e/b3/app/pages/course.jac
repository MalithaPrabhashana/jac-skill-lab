"""A course's screen: its name, its tabs (Notes, Concept Map, Quiz, Tutor, Progress) and the tab that is open."""

import from "@jac/runtime" { Link, RemoteError, navigate }

glob TABS: list[list[str]] = [
    ["notes", "📄 Notes"],
    ["map", "🕸️ Concept Map"],
    ["quiz", "✅ Quiz"],
    ["tutor", "💬 Tutor"],
    ["progress", "📈 Progress"],
];

def:pub page(*rest: str) -> JsxPage;
