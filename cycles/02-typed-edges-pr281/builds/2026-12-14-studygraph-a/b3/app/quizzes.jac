"""Quizzes: picking the concepts due for review, writing questions from the notes, grading answers and scheduling reviews."""

import random;
import from stdjac { ByError, RemoteRejected }

def:prot quiz_overview(course_id: str) -> QuizOverview;
def:prot start_quiz(course_id: str) -> QuizStart;
def:prot answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> AnswerResult;
def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizSummary;
def:prot quiz_summary(course_id: str, quiz_id: str) -> QuizSummary;
def my_quiz(c: Course, id: str) -> QuizSession;
def pick_concepts(c: Course, most: int) -> list[Concept];
def quiz_start(q: QuizSession) -> QuizStart;
def answer_of(item: QuizItem, index: int) -> AnswerResult;
def summary_of(c: Course, q: QuizSession) -> QuizSummary;
