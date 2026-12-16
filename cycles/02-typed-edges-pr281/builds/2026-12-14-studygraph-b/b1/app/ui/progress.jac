"""The Progress tab: course mastery, the study streak, quizzes over time, per-concept mastery and the weekly summary."""

import asyncio;

def ProgressTab(courseId: str, goTab: Callable[[str], None]) -> JsxElement;
