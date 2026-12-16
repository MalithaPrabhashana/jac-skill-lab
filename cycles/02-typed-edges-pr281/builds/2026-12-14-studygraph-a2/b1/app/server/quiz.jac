"""Quizzes: picking the due and weakest concepts, AI-written questions, grading answers and spaced repetition."""

import random;
import re;
import from stdjac { ByError, RemoteRejected, remove }

glob QUIZ_SIZE: int = 10;

def excerpt_for(c: Course, x: Concept, most: int = 1400) -> str;

def view_of(q: Quiz) -> QuizView;

def review_item(x: Concept, score: float = 0.0) -> ReviewItem;

def review_next(c: Course, most: int = 6) -> list[ReviewItem];

def results_of(c: Course, q: Quiz) -> QuizResults;

def owned_quiz(c: Course, id: str) -> Quiz;

def active_quiz(c: Course) -> Quiz | None;

def:prot quiz_overview(course_id: str) -> QuizOverview;

def:prot start_quiz(course_id: str) -> QuizStart;

def:prot answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> AnswerResult;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResults;

def:prot abandon_quiz(course_id: str, quiz_id: str) -> bool;
