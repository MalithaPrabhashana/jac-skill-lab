"""The Tutor tab: a chat that answers from the course's notes, streamed as it is written, with its sources."""

import from "@jac/runtime" { RemoteError }

def inline_parts(text: str, keyBase: str) -> list[any];

def Rich(text: str) -> JsxElement;

def Sources(cites: list[NoteRef]) -> JsxElement | None;

def TutorTab(courseId: str) -> JsxElement;
