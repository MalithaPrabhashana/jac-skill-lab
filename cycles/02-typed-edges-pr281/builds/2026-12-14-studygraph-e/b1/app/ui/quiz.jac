"""The Quiz tab: a spaced-repetition quiz of the concepts due for review, graded answers, and the results."""

import from "@jac/runtime" { Link, RemoteError }

glob LETTERS: list[str] = ["A", "B", "C", "D", "E", "F"];

def score_band(score: float) -> str;

def first_open(questions: list[QuestionView]) -> int;

def choice_class(q: QuestionView, i: int, picked: int) -> str;

def Feedback(q: QuestionView) -> JsxElement;

def Results(result: QuizResult, courseId: str, onAgain: any, onBack: any) -> JsxElement;

def QuizTab(courseId: str) -> JsxElement;
