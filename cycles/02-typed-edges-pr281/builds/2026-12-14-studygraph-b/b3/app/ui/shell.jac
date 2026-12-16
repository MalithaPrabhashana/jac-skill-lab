"""The app's frame: sign-in gate, the sidebar of courses, the course header and its five tabs, light and dark mode."""

import from "@jac/runtime" { RemoteError, navigate, sign_out, signed_in_as }

glob TABS: list[list[str]] = [
    ["notes", "Notes", "📄"],
    ["map", "Concept Map", "🕸️"],
    ["quiz", "Quiz", "🎯"],
    ["tutor", "Tutor", "💬"],
    ["progress", "Progress", "📈"],
];

def Shell(courseId: str, tab: str) -> JsxElement;
