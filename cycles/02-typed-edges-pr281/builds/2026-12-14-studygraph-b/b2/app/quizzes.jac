"""Quizzes: choosing the concepts that are due, writing and grading questions, and spaced repetition."""

import from stdjac { ByError, RemoteRejected, remove }

glob QUIZ_SIZE: int = 10;

glob DAY: float = 86400.0;

def weakness(c: Concept) -> float;

def pick_concepts(course: Course, size: int) -> list[Concept];

def excerpts_for(c: Concept) -> list[str];

def schedule_review(c: Concept, score: float);

def runs_of(course: Course) -> list[QuizRun];

def items_of(run: QuizRun) -> list[QuizItem];

def course_run(course: Course, quiz_id: str) -> QuizRun;

def run_item(run: QuizRun, item_id: str) -> QuizItem;

def correct_text(i: QuizItem) -> str;

def question_view(i: QuizItem) -> QuestionView;

def quiz_view(r: QuizRun) -> QuizView;

def active_run(course: Course) -> QuizRun | None;

def drop_run(r: QuizRun);

def forget_quizzes(course: Course);

def:prot quiz_overview(course_id: str) -> QuizOverview;

def:prot start_quiz(course_id: str) -> QuizView;

def:prot answer_question(course_id: str, quiz_id: str, item_id: str, response: str) -> QuestionView;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResult;

def:prot abandon_quiz(course_id: str, quiz_id: str) -> bool;
