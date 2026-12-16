"""The Progress tab: a course's mastery overall and per concept, its quizzes over time, and the AI weekly summary."""

import from "@jac/runtime" { RemoteError }

def:pub ProgressTab(course_id: str) -> JsxElement;

def:pub WeeklyCard(course_id: str) -> JsxElement;
