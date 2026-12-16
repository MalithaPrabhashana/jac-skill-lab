"""The Tutor tab: a chat that answers from the course's notes only, streamed as it is written, with note citations."""

import asyncio;
import from "@jac/runtime" { RemoteError }

obj Segment {
    has text: str,
        label: str = "",
        bold: bool = False;
}

def segments(text: str) -> list[Segment];

def title_for(label: str, refs: list[NoteRef]) -> str;

def Rich(text: str, refs: list[NoteRef]) -> JsxElement;

def TutorTab(course: CourseInfo) -> JsxElement;
