"""Quizzes: picking due concepts weakest first, AI-written questions, grading, and the spaced repetition schedule."""

import re;
import from datetime { datetime, timedelta, timezone }
import from stdjac { ByError, RemoteRejected }

glob QUIZ_SIZE: int = 10;

def course_quizzes(c: Course) -> list[Quiz];

def find_quiz(c: Course, quiz_id: str) -> Quiz;

def review_item(k: Concept) -> ReviewItem;

def due_concepts(c: Course) -> list[Concept];

def excerpt_for(k: Concept) -> str;

def question_view(i: int, it: QuizItem) -> QuizQuestion;

def right_answer(it: QuizItem) -> str;

def answer_view(i: int, it: QuizItem) -> AnswerResult;

def quiz_state(q: Quiz) -> QuizState;

def schedule(k: Concept, score: float);

def:prot quiz_overview(course_id: str) -> QuizOverview;

def:prot start_quiz(course_id: str, practice: bool = False) -> QuizState;

def:prot get_quiz(course_id: str, quiz_id: str) -> QuizState;

def:prot answer_question(course_id: str, quiz_id: str, index: int, response: str) -> AnswerResult;

def close_quiz(c: Course, q: Quiz);

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizSummary;
