"""The Progress tab: streak and quiz stats, quizzes over time, mastery per course and concept, and the weekly summary."""

import from "@jac/runtime" { Link }

glob CW: int = 640,
     CH: int = 200,
     PAD_L: int = 28,
     PAD_B: int = 26,
     PAD_T: int = 12;

def pct(x: float) -> str;

def tone(level: str) -> str;

def level_text(level: str) -> str;

def gen_label(t: float) -> str;

def QuizChart(days: list[DayCount]) -> JsxElement;

def:pub ProgressTab(course_id: str) -> JsxElement;
