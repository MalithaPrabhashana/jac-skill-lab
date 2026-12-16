import random;
import time;
import from stdjac { RemoteRejected, ByError, remove }

glob QUIZ_SIZE: int = 10;

def quiz_of(c: Course, id: str) -> Quiz;

def weakest_first(found: list[Concept]) -> list[Concept];

def passages_for(k: Concept) -> list[str];

def ask_for(number: int, k: Concept) -> Ask;

def checked(w: Written, a: Ask, k: Concept) -> Question | None;

def write_questions(c: Course, picked: list[Concept]) -> list[Question];

def question_view(q: Question) -> QuestionView;

def quiz_view(c: Course, q: Quiz) -> QuizView;

def due_in(c: Course, offset: int) -> list[Concept];

def:prot quiz_home(course: str, offset: int) -> QuizHome;

def:prot start_quiz(course: str, offset: int, ahead: bool) -> QuizView;

def:prot drop_quiz(course: str, quiz: str);

def:prot open_quiz(course: str, quiz: str) -> QuizView;

def mark(c: Course, x: Question, given: str) -> Grade;

def:prot answer_question(course: str, quiz: str, number: int, given: str) -> QuizView;
