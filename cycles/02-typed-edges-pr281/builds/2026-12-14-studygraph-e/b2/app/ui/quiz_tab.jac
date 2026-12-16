"""The Quiz tab: starting a quiz of due concepts, answering and grading each question, and the results screen."""

import from "@jac/runtime" { Link }

glob LETTERS: list[str] = ["A", "B", "C", "D", "E", "F"];

def pct(x: float) -> str;

def when_label(due: float, reviews: int) -> str;

def day_label(t: float) -> str;

def score_tone(s: float) -> str;

def:pub QuizTab(course_id: str, onChanged: Callable[[], any]) -> JsxElement;

def QuizResults(
    result: QuizResult, course_id: str, onAgain: Callable[[], any], starting: bool
) -> JsxElement;
