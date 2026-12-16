"""The Progress tab: mastery per concept and per course, the study streak, quizzes over time and the AI weekly summary."""

import from "@jac/runtime" { RemoteError }

glob MONTHS: list[str] = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
];

def:pub short_day(day: str) -> str;

def:pub bar_path(x: float, y: float, w: float, h: float) -> str;

def:pub band_label(m: float) -> str;

def:pub MasteryBars(rows: list[any], limit: int = 0) -> JsxElement;

def:pub QuizChart(days: list[DayStat]) -> JsxElement;

def:pub ScoreChart(days: list[DayStat]) -> JsxElement;

def:pub ProgressTab(courseId: str) -> JsxElement;
