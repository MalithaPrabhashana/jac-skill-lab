"""The Tutor tab: a per-course chat that answers from the student's own notes, streamed, with the notes it cites."""

import from "@jac/runtime" { RemoteError }

def label_cites(text: str, labels: list[str]) -> str;

def Rich(text: str, titles: list[str]) -> JsxElement;

def TutorTab(course_id: str) -> JsxElement;
