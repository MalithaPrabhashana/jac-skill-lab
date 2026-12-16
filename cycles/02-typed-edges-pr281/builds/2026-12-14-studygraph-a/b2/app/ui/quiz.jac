"""The Quiz tab: starting a quiz on due concepts, answering and seeing feedback, and the results screen."""

import from "@jac/runtime" { Link, RemoteError }

def pct(x: float) -> str;

def first_open(q: QuizView) -> int;

def score_class(s: float) -> str;

def ReviewList(items: list[ReviewItem], showNext: bool = True) -> JsxElement;

def QuizTab(courseId: str) -> JsxElement;
