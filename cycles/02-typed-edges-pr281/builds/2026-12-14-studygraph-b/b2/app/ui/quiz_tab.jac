"""The Quiz tab: starting a quiz on the concepts due for review, answering and seeing grades, and the results."""

import asyncio;
import from "@jac/runtime" { Link, RemoteError }

def:pub score_class(score: float) -> str;

def:pub QuizTab(courseId: str) -> JsxElement;
