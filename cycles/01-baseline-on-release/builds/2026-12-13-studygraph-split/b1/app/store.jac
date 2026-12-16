import time;
import re;
import datetime;
import from stdjac { RemoteRejected, jobj }

node Profile {
    has days: list[str] = [];
}

node Course {
    has name: str,
        created: float = 0.0;
}

node Note {
    has title: str,
        kind: str = "text",
        file: File | None = None,
        text: str = "",
        status: str = "queued",
        stage: str = "",
        error: str = "",
        created: float = 0.0;
}

node Concept {
    has name: str,
        key: str = "",
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        streak: int = 0,
        interval: float = 0.0,
        due: float = 0.0,
        last_score: float = -1.0,
        last_review: float = 0.0,
        created: float = 0.0;
}

edge HasNote: Course --> Note {}

edge HasConcept: Course --> Concept {}

edge FromNote: Concept --> Note {}

edge Relates: Concept --> Concept {
    has kind: str = "related to",
        origin: str = "ai";
}

glob active_notes: set[str] = set();

def now -> float;
def iso(ts: float) -> str;
def today -> str;
def my_courses -> list[Course];
def find_course(course_id: str) -> Course;
def course_of_note(n: Note) -> Course | None;
def find_note(note_id: str) -> Note;
def course_info(c: Course) -> CourseInfo;
def note_info(n: Note) -> NoteInfo;
def mark_active_day;
def concept_key(name: str) -> str;
def clip(text: str, most: int) -> str;
def course_of_concept(k: Concept) -> Course | None;
def find_concept(concept_id: str) -> Concept;
def concept_info(k: Concept) -> ConceptInfo;
def norm_relation(relation: str) -> str;
def norm_difficulty(difficulty: str) -> str;
def linked(a: Concept, b: Concept) -> bool;
def add_relation(a: Concept, b: Concept, relation: str, origin: str) -> bool;
def chunk_text(text: str, size: int) -> list[str];
def course_concepts(c: Course) -> list[Concept];

obj QuizItem {
    has id: str,
        concept_id: str,
        concept_name: str,
        kind: str,
        prompt: str,
        choices: list[str] = [],
        answer_index: int = -1,
        expected: str = "",
        explanation: str = "",
        excerpt: str = "";
}

node QuizSession {
    has created: float = 0.0,
        finished: float = 0.0,
        practice: bool = False,
        items: list[QuizItem] = [],
        grades: list[GradeResult] = [];
}

edge HasQuiz: Course --> QuizSession {}

def review_concept(k: Concept, score: float);
def excerpt_for(k: Concept, most: int) -> str;
def course_of_quiz(q: QuizSession) -> Course | None;
def find_quiz(quiz_id: str) -> QuizSession;
def weakness(k: Concept) -> float;

node ChatLog {
    has turns: list[ChatTurn] = [];
}

edge HasChat: Course --> ChatLog {}

def chat_log(c: Course) -> ChatLog;

node WeeklyReport {
    has generated: float = 0.0,
        summary: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

edge HasReport: Course --> WeeklyReport {}

def streak_info -> StreakInfo;
def ai_error(e: Exception) -> str;
