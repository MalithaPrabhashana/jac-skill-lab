"""Quizzes: choosing the concepts due for review, writing and grading questions, and scheduling the next review."""

import from stdjac { ByError, RemoteRejected }

glob QUIZ_SIZE: int = 10;

glob DAY: float = 86400.0;

def weakness_key(k: Concept) -> float;

def pick_concepts(course: Course) -> list[Concept];

def note_excerpts(k: Concept, wide: int) -> list[str];

def schedule(k: Concept, score: float);

def result_of(index: int, item: QuizItem) -> AnswerResult;

def quiz_view(q: Quiz) -> QuizView;

def course_quiz(course: Course, quiz_id: str) -> Quiz;

def quiz_summary(q: Quiz) -> QuizSummary;

def:prot quiz_home(course_id: str) -> QuizHome;

def:prot start_quiz(course_id: str) -> QuizView;

def:prot answer_question(
    course_id: str, quiz_id: str, index: int, choice: int, text: str
) -> AnswerResult;

def:prot skip_question(course_id: str, quiz_id: str, index: int) -> AnswerResult;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResult;
