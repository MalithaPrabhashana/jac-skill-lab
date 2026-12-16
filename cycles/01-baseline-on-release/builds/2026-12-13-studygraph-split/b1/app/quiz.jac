import random;
import from stdjac { RemoteRejected, ByError, remove, jobj }

def quiz_state(q: QuizSession) -> QuizState;
def open_quiz(c: Course) -> QuizSession | None;
def close_quiz(q: QuizSession);
def result_of(q: QuizSession) -> QuizResult;
def summary_of(q: QuizSession) -> QuizSummary;
def pick_concepts(c: Course, practice: bool) -> list[Concept];

def:prot quiz_home(course_id: str) -> QuizHome;
def:prot start_quiz(course_id: str, practice: bool = False) -> QuizStart;
def:prot answer_question(
    quiz_id: str, question_id: str, answer: str, choice: int = -1
) -> GradeResult;
def:prot finish_quiz(quiz_id: str) -> QuizResult;
def:prot quiz_result(quiz_id: str) -> QuizResult;
