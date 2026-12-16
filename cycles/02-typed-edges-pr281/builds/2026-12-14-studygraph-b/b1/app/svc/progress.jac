"""Progress: mastery per concept and course, the study streak, quizzes over time, and the AI weekly summary."""

import json;
import time;
import from stdjac { ByError, RemoteRejected }

glob DAY: float = 86400.0;

def day_of(ts: float) -> str;

def streaks(days: list[str]) -> list[int];

def day_stats(quizzes: list[Quiz], count: int) -> list[DayStat];

def summary_of(c: Course) -> SummaryView | None;

def:prot progress(course_id: str) -> ProgressView;

def:prot weekly_summary(course_id: str) -> SummaryView;

def:prot overview -> OverviewView;
