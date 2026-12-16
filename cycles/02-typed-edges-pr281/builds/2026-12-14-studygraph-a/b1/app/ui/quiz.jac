"""The Quiz tab: start or resume a quiz of due concepts, answer and see each graded, and the results with what to review."""

import from "@jac/runtime" { Link, RemoteError }

def:pub day_label(iso: str) -> str;

def:pub score_class(s: float) -> str;

def:pub QuizTab(courseId: str) -> JsxElement;
