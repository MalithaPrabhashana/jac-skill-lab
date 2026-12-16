"""Progress: mastery per concept and course, the study streak, quizzes over time and the AI's weekly summary."""

import from datetime { date, timedelta }
import from stdjac { ByError }

def streaks(days: list[str]) -> tuple[int, int];

def course_days(c: Course, most: int = 30) -> list[DayStat];

def latest_report(c: Course) -> Report | None;

def report_view(r: Report) -> WeeklySummary;

def week_stats(c: Course) -> str;

def:prot progress(course_id: str) -> ProgressView;

def:prot write_summary(course_id: str) -> SummaryResult;
