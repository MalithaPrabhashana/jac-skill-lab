"""The Tutor tab: a chat that answers from the course's own notes, streamed as it is written, with the notes it cites."""

import asyncio;
import from "@jac/runtime" { Link, RemoteError }

glob STARTERS: list[str] = [
    "Summarise my notes in five bullet points.",
    "What are the most important ideas I should know?",
    "Explain the hardest concept in my notes simply.",
    "Quiz me with one question from my notes.",
];

def:pub inline(text: str, key: str) -> list[JsxElement];

def:pub TutorTab(courseId: str) -> JsxElement;
