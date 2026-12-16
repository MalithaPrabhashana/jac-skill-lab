"""The progress dashboard: mastery per concept and course, the study streak, quizzes over time, and the weekly summary."""

import datetime;
import from stdjac { ByError, RemoteRejected, commit, remove }

glob CHART_DAYS: int = 14;

glob WEEK: float = 7 * 86400.0;

def day_of(ts: float) -> str;

def streaks(days: list[str]) -> tuple[int, int];

def finished_runs(course: Course) -> list[QuizRun];

def stat_of(c: Concept) -> ConceptStat;

def digest_of(course: Course) -> Digest | None;

def digest_view(d: Digest) -> DigestView;

def forget_digest(course: Course);

def:prot course_progress(course_id: str) -> ProgressView;

def:prot saved_summary(course_id: str) -> DigestView | None;

def:prot write_summary(course_id: str) -> DigestView;
