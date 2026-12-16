"""Quizzes: pick due concepts weakest first, have the AI write and grade questions, and schedule reviews.

The spaced-repetition rule is in `apply_review`: mastery moves 45% of the way toward each
score; a score of 0.6 or more lengthens the review interval (1 day, 3 days, then interval x
(1.5 + mastery)), a lower score makes the concept due again at once."""

import random;
import from stdjac { ByError, RemoteRejected, remove }

glob QUIZ_SIZE: int = 10,
     PASS: float = 0.6;

def:prot active_quiz(course_id: str) -> QuizView | None;
def:prot start_quiz(course_id: str) -> QuizReply;
def:prot answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> QuizReply;
def:prot get_quiz(course_id: str, quiz_id: str) -> QuizView;
def:prot abandon_quiz(course_id: str, quiz_id: str) -> bool;
def:prot quiz_history(course_id: str) -> list[QuizSummary];
def course_quiz(course: Course, quiz_id: str) -> Quiz;
def pick_concepts(course: Course) -> list[Concept];
def excerpts_for(concepts: list[Concept], most: int) -> list[Excerpt];
def apply_review(c: Concept, score: float) -> float;
def questions_of(quiz: Quiz) -> list[Question];
def tested(q: Question) -> Concept | None;
def view_of(quiz: Quiz) -> QuizView;
def finish(quiz: Quiz);
