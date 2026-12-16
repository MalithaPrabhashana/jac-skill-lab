"""The Tutor tab: a chat whose answers stream in, grounded in the student's notes, with the notes each answer cites."""

import asyncio;
import from "@jac/runtime" { RemoteError }

def:pub render_answer(text: str) -> list[JsxElement];

def:pub render_bold(text: str, prefix: str) -> list[JsxElement];

def:pub TutorTab(course_id: str, course_name: str) -> JsxElement;
