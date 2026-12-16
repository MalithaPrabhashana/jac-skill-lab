"""A course's quizzes: picking due concepts weakest first, writing questions, grading answers and spacing reviews."""

import from stdjac { ByError, RemoteRejected, remove }

def quiz_questions(q: Quiz) -> list[Question];

def tested(x: Question) -> Concept | None;

def question_view(x: Question) -> QuizQuestion;

def quiz_view(q: Quiz) -> QuizView;

def find_quiz(c: Course, quiz_id: str) -> Quiz;

def active_quiz(c: Course) -> Quiz | None;

def pick_concepts(c: Course, most: int = 10) -> list[Concept];

def:prot current_quiz(course_id: str) -> QuizView | None;

def:prot start_quiz(course_id: str) -> QuizStart;

def:prot answer_question(
    course_id: str, quiz_id: str, question_id: str, answer: str
) -> AnswerResult;

def review_item(x: Question) -> ReviewItem;

def result_of(c: Course, q: Quiz) -> QuizResult;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResult;

def:prot quiz_result(course_id: str, quiz_id: str) -> QuizResult;

def:prot quiz_history(course_id: str) -> list[QuizResult];

def:prot discard_quiz(course_id: str, quiz_id: str) -> bool;
