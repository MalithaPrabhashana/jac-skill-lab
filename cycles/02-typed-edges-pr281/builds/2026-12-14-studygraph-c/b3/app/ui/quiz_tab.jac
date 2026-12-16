"""The Quiz tab: start a quiz on due concepts, answer and get graded question by question, then see the results."""

import asyncio;
import from "@jac/runtime" { RemoteError }

def first_open(q: QuizView) -> int;

def tone(score: float) -> str;

def QuizTab(course: CourseInfo, on_changed: Callable[[], None]) -> JsxElement;
