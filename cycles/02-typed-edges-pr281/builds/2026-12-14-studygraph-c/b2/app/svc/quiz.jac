"""Quizzes on a course's weak spots: picking due concepts, writing and grading questions, and spaced-repetition scheduling."""

import random;
import from stdjac { ByError, RemoteRejected }

glob QUIZ_SIZE: int = 10;

glob DAY: float = 86400.0;

def excerpt_for(concept: Concept, most: int) -> str;

def schedule(concept: Concept, score: float);

def pick_concepts(course: Course) -> list[Concept];

def my_quiz(course: Course, quiz_id: str) -> Quiz;

def quiz_view(quiz: Quiz) -> QuizView;

def grade_view(item: QuizItem, index: int) -> GradeView;

def review_list(course: Course, most: int) -> list[ConceptInfo];

def quiz_summary(quiz: Quiz) -> QuizSummary;

def:prot quiz_overview(course_id: str) -> QuizOverview;

def:prot start_quiz(course_id: str) -> QuizView;

def:prot answer_question(course_id: str, quiz_id: str, index: int, response: str) -> GradeView;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResult;
