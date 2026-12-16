"""What StudyGraph keeps under each student's root: courses, notes, concepts and their links, and study days."""

import time;
import datetime;
import from stdjac { RemoteRejected }

node Profile {
    has days: list[str] = [];
}

node Course {
    has name: str,
        created: float = 0.0;
}

node Note {
    has title: str,
        kind: str,
        created: float = 0.0,
        text: str = "",
        status: str = "new",
        error: str = "",
        source: File | None = None;
}

edge Holds: Course --> Note {}

node Concept {
    has name: str,
        key: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        interval: float = 0.0,
        due: float = 0.0,
        last_score: float = 0.0,
        last_review: float = 0.0,
        created: float = 0.0;
}

edge Covers: Course --> Concept {}

edge Teaches: Note --> Concept {}

node QuizRun {
    has started: float = 0.0,
        finished: float = 0.0,
        score: float = 0.0,
        total: int = 0;
}

edge Took: Course --> QuizRun {}

node QuizItem {
    has position: int = 0,
        kind: str = "mc",
        question: str = "",
        choices: list[str] = [],
        answer_index: int = -1,
        ideal: str = "",
        explanation: str = "",
        concept_name: str = "",
        answered: bool = False,
        response: str = "",
        score: float = 0.0,
        feedback: str = "",
        mastery_after: float = 0.0;
}

edge Asks: QuizRun --> QuizItem {}

edge Tests: QuizItem --> Concept {}

node ChatTurn {
    has role: str = "user",
        text: str = "",
        at: float = 0.0,
        citations: list[str] = [];
}

edge Said: Course --> ChatTurn {}

node Digest {
    has written: float = 0.0,
        overview: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

edge Sums: Course --> Digest {}

edge Relates: Concept --> Concept {
    has kind: str = "related_to",
        suggested: bool = False;
}

def now -> float;

def today -> str;

def profile -> Profile;

def mark_active;

def my_courses -> list[Course];

def my_course(course_id: str) -> Course;

def notes_of(course: Course) -> list[Note];

def course_note(course: Course, note_id: str) -> Note;

def concept_key(name: str) -> str;

def concepts_of(course: Course) -> list[Concept];

def course_concept(course: Course, concept_id: str) -> Concept;

def concept_by_key(course: Course, key: str) -> Concept | None;

def course_mastery(course: Course) -> float;
