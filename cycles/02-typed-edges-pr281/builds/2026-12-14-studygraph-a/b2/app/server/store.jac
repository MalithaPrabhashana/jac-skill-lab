"""The kept graph of each student: courses, notes, concepts and their links, and finding a caller's own."""

import re;
import from stdjac { RemoteRejected, remove }

node Course {
    has name: str,
        created: float = 0.0;
}

node Note {
    has title: str,
        kind: str,
        file: File | None = None,
        text: str = "",
        status: str = "uploaded",
        error: str = "",
        created: float = 0.0;
}

node Concept {
    has name: str,
        key: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        interval_days: float = 0.0,
        next_review: float = 0.0,
        reviews: int = 0,
        last_score: float = -1.0,
        last_reviewed: float = 0.0,
        created: float = 0.0;
}

obj QuizItem {
    has concept_id: str,
        concept_name: str,
        kind: str,
        prompt: str,
        options: list[str] = [],
        correct_index: int = -1,
        model_answer: str = "",
        explanation: str = "",
        answered: bool = False,
        answer: str = "",
        chosen: int = -1,
        score: float = 0.0,
        feedback: str = "",
        missing: str = "";
}

node QuizSession {
    has created: float = 0.0,
        finished: bool = False,
        finished_at: float = 0.0,
        score: float = 0.0,
        items: list[QuizItem] = [];
}

obj ChatTurn {
    has role: str,
        text: str,
        created: float = 0.0,
        cited: list[str] = [],
        failed: bool = False;
}

node ChatLog {
    has turns: list[ChatTurn] = [];
}

node WeeklyReport {
    has overview: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        created: float = 0.0,
        basis: str = "";
}

edge Covers: Note --> Concept {}

edge Relation: Concept --> Concept {
    has kind: str = "related_to",
        reason: str = "";
}

def concept_key(name: str) -> str;

def owned_course(course_id: str) -> Course;

def owned_note(course: Course, note_id: str) -> Note;

def owned_concept(course: Course, concept_id: str) -> Concept;

def course_notes(course: Course) -> list[Note];

def course_concepts(course: Course) -> list[Concept];

def course_links(course: Course) -> list[Relation];

def mastery_band(mastery: float) -> str;

def course_mastery(course: Course) -> float;

def course_info(c: Course) -> CourseInfo;

def note_info(n: Note) -> NoteInfo;

def concept_info(c: Concept) -> ConceptInfo;

def link_info(e: Relation) -> LinkInfo;

def prune_orphans(course: Course) -> int;

def clean_name(name: str, what: str) -> str;
