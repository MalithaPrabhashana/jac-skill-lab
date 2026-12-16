"""The Progress tab: mastery per concept and course, study streak, quizzes over time, AI weekly summary."""

import asyncio;
import from "@jac/runtime" { RemoteError, navigate }

glob CHART_W: float = 900.0,
     CHART_H: float = 220.0,
     PAD_L: float = 30.0,
     PAD_R: float = 26.0,
     PAD_T: float = 12.0,
     PAD_B: float = 42.0;

def day_label(day: str, long: bool) -> str;

def bar_path(x: float, y: float, w: float, h: float) -> str;

def QuizChart(days: list[DayCount]) -> JsxElement;

def SummaryCard(courseId: str, initial: SummaryInfo | None) -> JsxElement;

def ProgressTab(courseId: str) -> JsxElement;
