"""Quizzes: picking the concepts due for review, AI-written questions and grading, and spaced repetition."""

import random;
import re;
import time;
import from stdjac { RemoteRejected, remove }

glob QUIZ_SIZE: int = 10;

glob DAY: float = 86400.0;

glob RETRY_SOON: float = 600.0;

glob MAX_INTERVAL_DAYS: float = 60.0;

def words_of(text: str) -> list[str];

def excerpt_for(concept: Concept, most: int = 1200) -> str;

def review_item(c: Concept) -> ReviewItem;

def apply_review(c: Concept, score: float);

def question_view(i: int, it: QuizItem) -> QuestionView;

def quiz_view(q: QuizSession) -> QuizView;

def owned_quiz(course: Course, quiz_id: str) -> QuizSession;

def active_quiz(course: Course) -> QuizSession | None;

def pick_concepts(course: Course, practice: bool) -> list[Concept];

def build_items(picked: list[Concept]) -> list[QuizItem];

def:prot quiz_status(course_id: str) -> QuizStatus;

def:prot start_quiz(course_id: str, practice: bool = False) -> QuizView;

def:prot abandon_quiz(course_id: str, quiz_id: str) -> bool;

def:prot answer_question(
    course_id: str, quiz_id: str, index: int, answer: str = "", chosen: int = -1
) -> QuestionView;

def:prot skip_question(course_id: str, quiz_id: str, index: int) -> QuestionView;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResult;

def:prot quiz_history(course_id: str) -> list[QuizSummary];
