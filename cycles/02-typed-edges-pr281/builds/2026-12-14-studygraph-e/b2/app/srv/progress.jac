"""Progress: mastery per concept and per course, the study streak, quizzes over time, and the AI weekly summary."""

import json;
import time;
import from stdjac { RemoteRejected, ByError }

glob DAY_SECONDS: float = 86400.0;

def day_key(t: float, offset_min: int) -> str;

def day_label(t: float, offset_min: int) -> str;

def done_quizzes(c: Course) -> list[Quiz];

def quiz_score(q: Quiz) -> float;

def course_progress(c: Course) -> CourseProgress;

def day_num(t: float, offset_min: int) -> int;

def streaks(days: set[int], today: int) -> list[int];

def:prot progress(course_id: str, tz_offset_min: int = 0) -> ProgressView;

def summary_view(c: Course) -> SummaryView | None;

def:prot get_weekly_summary(course_id: str) -> SummaryView | None;

def:prot make_weekly_summary(course_id: str, tz_offset_min: int = 0) -> SummaryView;
