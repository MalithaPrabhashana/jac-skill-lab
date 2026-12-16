"""Progress: study streaks, quizzes over time, mastery per course and concept, and the AI weekly summary."""

import datetime;
import from stdjac { ByError }

glob WINDOW: int = 30;

def:prot overview -> Overview;
def:prot course_progress(course_id: str) -> CourseProgress;
def:prot weekly_summary(course_id: str) -> WeeklySummary;
def:prot refresh_weekly_summary(course_id: str) -> WeeklySummary;
def day_list(counts: dict[str, list[float]]) -> list[DayStat];
def summary_view(s: Summary) -> WeeklySummary;
