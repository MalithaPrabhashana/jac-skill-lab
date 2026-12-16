import time;
import from stdjac { ByError, RemoteRejected, remove }

glob DAYS_SHOWN: int = 28;

def quiz_days(quizzes: list[Quiz], today: int, offset: int) -> list[QuizDay];

def streak_now(offset: int) -> int;

def summary_of(course: Course) -> SummaryView | None;

def concept_state(concept: Concept) -> ConceptState;

def week_answers(quizzes: list[Quiz]) -> list[WeekAnswer];

def:prot my_streak(offset: int) -> int;

def:prot course_progress(course_id: str, offset: int) -> ProgressView;

def:prot write_summary(course_id: str) -> SummaryView;
