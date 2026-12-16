"""Quizzes: pick due concepts weakest first, have the model write and grade questions, and reschedule each concept."""

import math;
import from stdjac { ByError, RemoteRejected }

obj QuizStart {
    has quiz: QuizView | None = None,
        error: str = "";
}

obj AnswerOutcome {
    has question: QuestionView | None = None,
        error: str = "";
}

glob QUIZ_SIZE: int = 10;

def excerpt_for(k: Concept) -> str;

def pick_concepts(c: Course) -> list[Concept];

def item_view(i: int, it: QuizItem) -> QuestionView;

def quiz_view(c: Course, q: Quiz) -> QuizView;

def active_quiz(c: Course) -> Quiz | None;

def find_quiz(c: Course, qid: str) -> Quiz;

def schedule(k: Concept, score: float);

def:prot get_active_quiz(course_id: str) -> QuizView | None;

def:prot start_quiz(course_id: str) -> QuizStart;

def:prot answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> AnswerOutcome;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResult;

def:prot discard_quiz(course_id: str, quiz_id: str) -> bool;
