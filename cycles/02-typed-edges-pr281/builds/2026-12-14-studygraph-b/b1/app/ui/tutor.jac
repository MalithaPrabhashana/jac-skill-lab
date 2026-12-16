"""The Tutor tab: a chat that answers from the student's own notes, streams its replies and cites the notes it used."""

import from "@jac/runtime" { RemoteError }

def inline(text: str, key: str) -> list[any];

def rich(text: str) -> list[any];

def TutorTab(courseId: str, goTab: Callable[[str], None]) -> JsxElement;
