import asyncio;
import from "@jac/runtime" { Link, navigate, RemoteError }

glob TABS: list[list[str]] = [
    ["notes", "📄 Notes"],
    ["map", "🕸️ Concept Map"],
    ["quiz", "📝 Quiz"],
    ["tutor", "💬 Tutor"],
    ["progress", "📈 Progress"],
];

def:pub page(id: str, tab: str) -> JsxPage;
