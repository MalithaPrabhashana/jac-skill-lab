"""The progress dashboard: mastery per concept and course, the study streak, quizzes over time, and the AI weekly summary."""

import from datetime { datetime, timedelta, timezone, date }
import from stdjac { ByError, RemoteRejected }

def local_day(iso: str, tz_minutes: int) -> str;

def today_local(tz_minutes: int) -> date;

def all_activity -> list[Activity];

def streaks(days: set[str], today: date) -> tuple[int, int];

def summary_view(s: Summary) -> SummaryView;

def:prot course_progress(course_id: str, tz_minutes: int = 0) -> ProgressReport;

def:prot make_summary(course_id: str, tz_minutes: int = 0) -> SummaryView;
