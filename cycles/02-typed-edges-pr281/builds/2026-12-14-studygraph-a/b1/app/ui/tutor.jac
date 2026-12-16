"""The Tutor tab: a chat that answers from the student's own notes, streamed as it is written, with the notes it cites."""

import from "@jac/runtime" { Link, RemoteError }

def:pub rich_parts(text: str) -> list[list[str]];

def:pub RichText(text: str) -> JsxElement;

def:pub TutorTab(courseId: str) -> JsxElement;
