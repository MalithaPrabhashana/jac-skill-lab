"""Progress: mastery per concept and course, the study streak, quizzes over time, and the AI's weekly summary."""

import from datetime { date, timedelta }
import from stdjac { ByError, RemoteRejected, remove }

def:prot course_progress(course_id: str) -> ProgressView;
def:prot weekly_summary(course_id: str, refresh: bool = False) -> WeeklyView;
def streaks(days: list[str]) -> list[int];
def weekly_view(w: WeeklyNote) -> WeeklyView;
def finished_quizzes(c: Course) -> list[QuizSession];
