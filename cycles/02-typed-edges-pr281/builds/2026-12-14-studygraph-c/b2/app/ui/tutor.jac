"""The Tutor tab: a chat that answers from the course's notes as it writes, citing the notes, with its history kept."""

import from "@jac/runtime" { RemoteError }

glob STARTERS: list[str] = [
    "Summarise the key ideas in my notes",
    "Which concepts should I understand first?",
    "Explain the hardest concept in simple terms",
    "How are the main topics in my notes connected?",
];

def inline(text: str, titles: dict[str, str], onCite: any, keyBase: str) -> list[any];

def Markdown(text: str, titles: dict[str, str], onCite: any) -> JsxElement;

def TutorTab(courseId: str, onGo: any) -> JsxElement;
