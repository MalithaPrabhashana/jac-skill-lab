import random;
import time;
import from stdjac { ByError, RemoteRejected, remove }

glob SIZE: int = 10;

def quiz_in(course: Course, id: str) -> Quiz;

def open_quiz(course: Course) -> Quiz | None;

def question_card(q: Question) -> QuestionCard;

def quiz_score(quiz: Quiz) -> float;

def quiz_card(quiz: Quiz) -> QuizCard;

def topics_for(chosen: list[Concept]) -> list[Topic];

def usable(d: Draft, kind: QuestionKind) -> bool;

def:prot quiz_desk(course_id: str) -> QuizDesk;

def:prot see_quiz(course_id: str, quiz_id: str) -> QuizCard;

def:prot start_quiz(course_id: str, ahead: bool) -> QuizReply;

def:prot answer_question(
    course_id: str, quiz_id: str, question_id: str, choice: int, reply: str
) -> QuizReply;

def:prot end_quiz(course_id: str, quiz_id: str) -> QuizReply;
