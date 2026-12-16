"""The Progress tab: mastery per concept and course, study streak, quizzes over time and the AI weekly summary."""

import asyncio;
import from "@jac/runtime" { RemoteError }

glob CHART_W: int = 720;

glob CHART_H: int = 210;

def day_name(day: str, long: bool = False) -> str;

def tz_offset -> int;

def QuizChart(days: list[DayCount]) -> JsxElement;

def CourseBars(courses: list[CourseProgress], current: str, onPick: any) -> JsxElement;

def SummaryCard(courseId: str, summary: WeeklySummary | None, onSaved: any) -> JsxElement;

def ProgressTab(courseId: str, onGo: any, onPickCourse: any) -> JsxElement;
