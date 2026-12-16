"""What each student keeps under their own root: courses, and each course's notes and concepts."""

import time;
import re;
import from stdjac { Message, RemoteRejected, remove }

node Course {
    has name: str,
        created: float = 0.0;
}

node Note {
    has title: str,
        kind: str,
        status: str = "uploaded",
        error: str = "",
        created: float = 0.0,
        text: str = "",
        file: File | None = None,
        concept_count: int = 0;
}

def now -> float;

def my_courses -> list[Course];

def owned_course(id: str) -> Course;

def notes_of(course: Course) -> list[Note];

def owned_note(course: Course, id: str) -> Note;

def note_info(n: Note, busy: bool = False) -> NoteInfo;

def course_info(c: Course) -> CourseInfo;

def clean_name(text: str, most: int) -> str;

def remove_course(c: Course);

node Concept {
    has name: str,
        key: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        interval: float = 0.0,
        next_review: float = 0.0,
        last_score: float = 0.0,
        last_review: float = 0.0,
        sources: list[str] = [],
        created: float = 0.0;
}

edge Rel: Concept --> Concept {
    has kind: str = "related to";
}

def concepts_of(course: Course) -> list[Concept];

def owned_concept(course: Course, id: str) -> Concept;

def concept_info(c: Concept) -> ConceptInfo;

def name_key(name: str) -> str;

def link_infos(course: Course) -> list[LinkInfo];

def linked(a: Concept, b: Concept) -> bool;

def connect(a: Concept, b: Concept, kind: str) -> bool;

def course_mastery(course: Course) -> float;

def forget_source(course: Course, note_id: str);

obj QuizItem {
    has concept_id: str,
        concept: str,
        kind: str,
        prompt: str,
        choices: list[str] = [],
        correct_choice: int = 0,
        model_answer: str = "",
        explanation: str = "",
        source: str = "",
        answered: bool = False,
        answer: str = "",
        score: float = 0.0,
        feedback: str = "",
        answered_at: float = 0.0;
}

node Quiz {
    has created: float = 0.0,
        items: list[QuizItem] = [],
        finished: bool = False,
        finished_at: float = 0.0,
        extra: int = 0;
}

def apply_review(c: Concept, score: float);

def quizzes_of(course: Course) -> list[Quiz];

node ChatLog {
    has entries: list[ChatEntry] = [],
        history: list[Message] = [];
}

def chat_of(course: Course) -> ChatLog;
