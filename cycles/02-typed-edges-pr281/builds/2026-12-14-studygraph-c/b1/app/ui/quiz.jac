"""The Quiz tab: start a spaced-repetition quiz, answer and get graded question by question, then see the results."""

import from "@jac/runtime" { RemoteError }

glob LETTERS: list[str] = ["A", "B", "C", "D", "E"];

def first_open(quiz: QuizView) -> int;
def score_band(score: float) -> str;
def due_text(ts: float) -> str;
def QuizResults(summary: QuizSummary, on_again: any, on_home: any) -> JsxElement;
def QuizTab(course_id: str, on_changed: any) -> JsxElement;
