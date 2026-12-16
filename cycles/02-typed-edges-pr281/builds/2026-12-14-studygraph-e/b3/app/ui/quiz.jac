"""The Quiz tab: starting a quiz on due concepts, answering and seeing feedback, and the results with what to review."""

import from "@jac/runtime" { Link, RemoteError }

glob LETTERS: list[str] = ["A", "B", "C", "D", "E", "F"];

def score_class(score: float) -> str;

def first_open(q: QuizView) -> int;

def QuizTab(course_id: str, onChanged: any) -> JsxElement;

def QuizResults(result: QuizResult, course_id: str, onAgain: any, onBack: any) -> JsxElement;
