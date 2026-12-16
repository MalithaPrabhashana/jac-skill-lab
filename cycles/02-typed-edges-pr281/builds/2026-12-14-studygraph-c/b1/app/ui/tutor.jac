"""The Tutor tab: a chat that answers from the course's notes, streams its answers and cites the notes it used."""

import asyncio;
import from "@jac/runtime" { RemoteError }

def inline_parts(text: str, refs: list[NoteRef], on_cite: any) -> list[any];
def RichText(text: str, refs: list[NoteRef], on_cite: any) -> JsxElement;
def TutorTab(course_id: str) -> JsxElement;
