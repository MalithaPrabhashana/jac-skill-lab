"""Progress: mastery per concept and per course, the study streak, quizzes over time and the weekly summary."""

import time;
import from stdjac { ByError }

glob DAY: int = 86400,
     CHART_DAYS: int = 30,
     SUMMARY_AGE: int = 7 * 86400;

node Summary {
    has overview: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        created: float = 0.0,
        quizzes: int = 0,
        answers: int = 0;
}

def day_of(ts: float, tz: int) -> int;

def day_label(d: int) -> str;

def day_key(d: int) -> str;

def mastery_of(c: Course) -> CourseMastery;

def quiz_time(q: Quiz) -> float;

def activity_days(tz: int) -> set[int];

def last_activity(c: Course) -> float;

def streaks(days: set[int], today: int) -> list[int];

def summary_of(c: Course) -> Summary | None;

def summary_view(s: Summary) -> WeeklySummary;

def:prot progress(course_id: str, tz: int = 0) -> ProgressView;

def:prot weekly_summary(course_id: str, refresh: bool = False) -> SummaryResult;
