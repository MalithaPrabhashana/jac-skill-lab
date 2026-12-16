"""The Quiz tab: start a quiz on due concepts, answer and get graded question by question, then see the results."""

import from "@jac/runtime" { Link }

def score_tone(score: float) -> str;

def score_word(score: float) -> str;

def QuizTab(courseId: str) -> JsxElement;
