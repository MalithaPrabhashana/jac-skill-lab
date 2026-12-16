"""The Quiz tab: starting a spaced-repetition quiz, answering and getting graded, and the results with what to review next."""

import asyncio;
import from "@jac/runtime" { Link, RemoteError }

def score_class(score: float) -> str;

def pct(value: float) -> str;

def when(iso: str) -> str;
def local_day(iso: str) -> str;

def:pub QuizTab(courseId: str) -> JsxElement;
