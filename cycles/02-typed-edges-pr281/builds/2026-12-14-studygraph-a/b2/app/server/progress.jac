"""Progress: mastery per concept and course, the study streak, quizzes over time and the weekly summary."""

import datetime;
import time;
import from stdjac { RemoteRejected, remove }

glob DAY: float = 86400.0;

glob CHART_DAYS: int = 30;

def day_of(ts: float, tz_minutes: int) -> str;

def standing_of(c: Course) -> CourseStanding;

def course_activity(c: Course, tz_minutes: int) -> set[str];

def run_lengths(days: set[str], today: str) -> tuple[int, int];

def basis_of(c: Course) -> str;

def report_of(c: Course) -> WeeklyReport | None;

def summary_of(c: Course, r: WeeklyReport) -> WeeklySummary;

def:prot get_progress(course_id: str, tz_minutes: int = 0) -> ProgressView;

def:prot write_weekly_summary(course_id: str) -> WeeklySummary;
