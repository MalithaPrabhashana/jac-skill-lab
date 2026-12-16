"""The Progress tab: mastery per concept and per course, the study streak, quizzes over time and the AI weekly summary."""

import asyncio;
import from "@jac/runtime" { Link, RemoteError }

def:pub QuizChart(days: list[DayStat]) -> JsxElement;

def bar_path(x: float, y: float, bw: float, bh: float) -> str;

def:pub ProgressTab(courseId: str) -> JsxElement;
