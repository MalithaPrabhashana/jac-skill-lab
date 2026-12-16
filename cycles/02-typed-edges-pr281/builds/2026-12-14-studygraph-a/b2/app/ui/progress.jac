"""The Progress tab: streak, mastery per concept and course, quizzes over time and the weekly summary."""

import from "@jac/runtime" { Link, RemoteError }

def pct(x: float) -> str;

def ymd(d: any) -> str;

def short_day(day: str) -> str;

def StatTile(label: str, value: str, note: str = "") -> JsxElement;

def QuizChart(days: list[DayCount]) -> JsxElement;

def bar_path(x: float, base: float, w: float, hgt: float) -> str;

def Calendar(days: list[str], today: str) -> JsxElement;

def BandBar(s: CourseStanding) -> JsxElement;

def ProgressTab(courseId: str) -> JsxElement;
