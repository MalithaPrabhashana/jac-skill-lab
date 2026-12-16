import random;
import threading;
import time;
import from stdjac { ByError, RemoteRejected, commit, remove }

glob QUIZ_SIZE: int = 10,
     grading: threading.Lock = threading.Lock();

def quiz_in(course: Course, id: str) -> Quiz;

def question_in(quiz: Quiz, id: str) -> Question;

def finished_quizzes(course: Course) -> list[Quiz];

def open_quiz_of(course: Course) -> Quiz | None;

def surroundings(text: str, quote: str, name: str) -> str;

def evidence(concept: Concept) -> str;

def question_from(written: WrittenQuestion, brief: QuestionBrief) -> Question | None;

def question_view(question: Question) -> QuestionView;

def review_next(quiz: Quiz) -> list[ReviewNext];

def quiz_view(quiz: Quiz) -> QuizView;

def record_review(question: Question, score: float, right: str, missing: str);

def close_quiz(quiz: Quiz);

def:prot quiz_home(course_id: str) -> QuizHome;

def:prot start_quiz(course_id: str, ahead: bool = False) -> QuizView;

def:prot answer_question(course_id: str, quiz_id: str, question_id: str, given: str) -> QuizView;

def:prot end_quiz(course_id: str, quiz_id: str) -> QuizView | None;

def:prot open_quiz(course_id: str, quiz_id: str) -> QuizView;
