"""What each student keeps under their root: courses, notes, concepts and their links, quizzes, chats, activity."""

import time;
import uuid;
import from stdjac { RemoteRejected }

obj QuizItem {
    has concept_id: str,
        concept: str,
        kind: str,
        prompt: str,
        options: list[str] = [],
        correct_option: int = -1,
        reference_answer: str = "",
        explanation: str = "",
        answered: bool = False,
        given: str = "",
        score: float = 0.0,
        correct: bool = False,
        feedback: str = "",
        mastery_before: float = 0.0,
        mastery_after: float = 0.0,
        next_review: float = 0.0;
}

node Course {
    has id: str,
        name: str,
        created: float;
}

node Note {
    has id: str,
        title: str,
        kind: str,
        ctype: str = "",
        status: str = "processing",
        stage: str = "",
        error: str = "",
        created: float = 0.0,
        text: str = "",
        file: File | None = None;
}

node Concept {
    has id: str,
        name: str,
        key: str,
        definition: str,
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        interval: float = 0.0,
        next_review: float = 0.0,
        created: float = 0.0;
}

node Quiz {
    has id: str,
        created: float,
        finished: bool = False,
        finished_at: float = 0.0,
        items: list[QuizItem] = [];
}

node ChatLog {
    has entries: list[ChatEntry] = [];
}

node Summary {
    has generated: float = 0.0,
        headline: str = "",
        strong_areas: list[str] = [],
        weak_areas: list[str] = [],
        next_steps: list[str] = [];
}

node Activity {
    has stamps: list[float] = [];
}

edge HasNote: Course --> Note {}

edge HasConcept: Course --> Concept {}

edge FromNote: Concept --> Note {}

edge Relates: Concept --> Concept {
    has kind: str = "related to";
}

edge HasQuiz: Course --> Quiz {}

edge HasChat: Course --> ChatLog {}

edge HasSummary: Course --> Summary {}

glob DAY: float = 86400.0;

def new_id -> str;

def now -> float;

def concept_key(name: str) -> str;

def my_courses -> list[Course];

def find_course(cid: str) -> Course;

def course_notes(c: Course) -> list[Note];

def course_concepts(c: Course) -> list[Concept];

def find_note(c: Course, nid: str) -> Note;

def find_concept(c: Course, kid: str) -> Concept;

def concept_notes(k: Concept) -> list[Note];

def note_concepts(n: Note) -> list[Concept];

def note_info(c: Course, n: Note) -> NoteInfo;

def concept_info(k: Concept) -> ConceptInfo;

def average_mastery(ks: list[Concept]) -> float;

def course_info(c: Course) -> CourseInfo;

def course_chat(c: Course) -> ChatLog;

def course_quizzes(c: Course) -> list[Quiz];

def course_summary(c: Course) -> Summary | None;

def my_activity -> Activity;

def log_activity;

def band(m: float) -> str;

def purge_course(c: Course);
