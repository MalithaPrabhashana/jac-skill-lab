"""The Progress tab: mastery per concept and per course, streak, a chart of quizzes over time, and the AI weekly summary."""

import asyncio;
import from "@jac/runtime" { RemoteError }

def short_day(key: str) -> str;

def QuizChart(days: list[DayCount]) -> JsxElement;

def ProgressTab(course: CourseInfo) -> JsxElement;
