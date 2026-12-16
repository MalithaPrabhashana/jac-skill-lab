"""The app: the sign-in screen, or the sidebar of courses and the selected course's tabs."""

import asyncio;

import from "@jac/runtime" { RemoteError, sign_out, signed_in_as }

glob TABS: list[list[str]] = [
    ["notes", "📄 Notes"],
    ["map", "🕸️ Concept Map"],
    ["quiz", "🎯 Quiz"],
    ["tutor", "💬 Tutor"],
    ["progress", "📈 Progress"],
];

def stored(key: str, fallback: str) -> str;

def apply_theme(theme: str);

def:pub page -> JsxPage;
