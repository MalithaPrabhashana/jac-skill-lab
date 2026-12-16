"""The Progress tab: mastery per concept and per course, the study streak, a quiz chart and the AI weekly summary."""

import from "@jac/runtime" { Link }

glob CHART_W: int = 920,
     CHART_H: int = 210;

def pct(x: float) -> str;

def QuizChart(days: list[DayCount]) -> JsxElement;

def ProgressTab(courseId: str) -> JsxElement;
