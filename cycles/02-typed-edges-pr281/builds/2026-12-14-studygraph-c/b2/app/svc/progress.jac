"""Progress: mastery per concept and per course, study streaks, quizzes per day and the AI weekly summary."""

import time;
import from stdjac { ByError, remove }

glob DAY: float = 86400.0;

glob SPAN: int = 28;

def day_number(stamp: float, tz_offset: int) -> int;

def day_label(day: int) -> str;

def streaks(active: list[int], today: int) -> list[int];

def course_progress(course: Course) -> CourseProgress;

def summary_view(summary: Summary) -> WeeklySummary;

def latest_summary(course: Course) -> Summary | None;

def finished_quizzes(course: Course) -> list[Quiz];

def:prot progress(course_id: str, tz_offset: int = 0) -> ProgressView;

def:prot make_summary(course_id: str, tz_offset: int = 0) -> SummaryResult;
