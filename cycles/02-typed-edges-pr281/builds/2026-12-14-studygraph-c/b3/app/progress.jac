"""Progress: mastery per concept and course, the study streak, quizzes over time, and the AI weekly summary."""

import from datetime { datetime, timezone, timedelta }
import from stdjac { ByError }

obj SummaryResult {
    has summary: WeeklySummaryView | None = None,
        error: str = "";
}

def day_key(ts: float, offset: int) -> str;

def streaks(days: list[str], today: str, yesterday: str) -> list[int];

def course_mastery(c: Course) -> CourseMastery;

def summary_view(s: Summary) -> WeeklySummaryView;

def:prot dashboard(course_id: str, tz_offset: int = 0) -> Dashboard;

def:prot generate_summary(course_id: str, tz_offset: int = 0) -> SummaryResult;
