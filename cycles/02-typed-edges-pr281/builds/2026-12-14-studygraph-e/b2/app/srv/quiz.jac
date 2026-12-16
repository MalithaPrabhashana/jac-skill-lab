"""Quizzes: choosing due concepts weakest first, AI-written questions, grading, spaced-repetition updates and results."""

import re;
import random;
import from stdjac { RemoteRejected, ByError, commit }

glob QUIZ_SIZE: int = 10,
     DAY: float = 86400.0;

def apply_review(k: Concept, score: float) -> float;

def excerpt_for(k: Concept, size: int = 900) -> str;

def pick_concepts(course: Course) -> list[Concept];

def question_view(q: Question, k: Concept | None) -> QuestionView;

def concept_of_question(q: Question) -> Concept | None;

def questions_of(quiz: Quiz) -> list[Question];

def quiz_view(quiz: Quiz) -> QuizView;

def quiz_of(course: Course, quiz_id: str) -> Quiz;

def active_quiz(course: Course) -> Quiz | None;

def:prot get_active_quiz(course_id: str) -> QuizView | None;

def:prot quiz_overview(course_id: str) -> QuizOverview;

def:prot start_quiz(course_id: str) -> QuizView;

def:prot answer_question(course_id: str, quiz_id: str, position: int, answer: str) -> QuestionView;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResult;

def:prot abandon_quiz(course_id: str, quiz_id: str) -> bool;
