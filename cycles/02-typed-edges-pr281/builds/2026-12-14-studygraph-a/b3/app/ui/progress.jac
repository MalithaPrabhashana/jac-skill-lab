"""The Progress tab: mastery per concept and per course, the study streak, quizzes over time and the AI weekly summary."""

import from "@jac/runtime" { Link, RemoteError }

def level(mastery: float) -> str;
def pct(value: float) -> str;
def short_day(day: str) -> str;

def:pub QuizChart(days: list[DayCount]) -> JsxElement;
def:pub MasteryRow(name: str, mastery: float, sub: str) -> JsxElement;
def:pub ProgressTab(courseId: str) -> JsxElement;
