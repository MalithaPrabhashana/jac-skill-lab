"""Each user's study graph: courses, notes, concepts and their links, quizzes, chat and activity.

Everything hangs off the signed-in caller's `root`, so one user never reaches another's data:
every lookup by id walks down from `root` rather than resolving an id directly."""

import time;
import datetime;
import from stdjac { Message, RemoteRejected }

node Course {
    has name: str,
        description: str = "",
        created: float = 0.0;
}

node Note {
    has title: str,
        kind: str,
        text: str = "",
        status: str = "uploaded",
        stage: str = "",
        percent: int = 0,
        error: str = "",
        created: float = 0.0,
        size: int = 0,
        source: File | None = None;
}

node Concept {
    has name: str,
        key: str,
        definition: str,
        difficulty: str = "medium",
        mastery: float = 0.0,
        interval_days: float = 0.0,
        reps: int = 0,
        reviews: int = 0,
        next_review: float = 0.0,
        last_reviewed: float = 0.0,
        last_score: float = -1.0,
        created: float = 0.0;
}

edge FromNote: Concept --> Note {}

edge Relates: Concept --> Concept {
    has kind: str = "related_to";
}

node Quiz {
    has created: float,
        status: str = "active",
        current: int = 0,
        score: float = 0.0,
        finished: float = 0.0;
}

node Question {
    has order: int,
        concept: str,
        kind: str,
        prompt: str,
        choices: list[str] = [],
        correct_choice: int = -1,
        reference: str = "",
        answered: bool = False,
        answer: str = "",
        score: float = 0.0,
        verdict: str = "",
        right: str = "",
        missing: str = "",
        before: float = 0.0,
        after: float = 0.0;
}

edge Tests: Question --> Concept {}

node Chat {
    has history: list[Message] = [];
}

node ChatEntry {
    has role: str,
        text: str,
        citations: list[str] = [],
        created: float = 0.0,
        failed: bool = False;
}

node Summary {
    has headline: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [],
        generated: float = 0.0;
}

node Activity {
    has day: str,
        quizzes: int = 0,
        questions: int = 0,
        score_total: float = 0.0,
        notes: int = 0,
        chats: int = 0;
}

glob DAY: float = 86400.0;

def now -> float;
def day_of(ts: float) -> str;
def concept_key(name: str) -> str;
def level_of(mastery: float) -> str;
def my_course(course_id: str) -> Course;
def course_note(course: Course, note_id: str) -> Note;
def course_concept(course: Course, concept_id: str) -> Concept;
def notes_of(course: Course) -> list[Note];
def concepts_of(course: Course) -> list[Concept];
def course_info(course: Course) -> CourseInfo;
def note_info(note: Note) -> NoteInfo;
def concept_info(c: Concept) -> ConceptInfo;
def today_activity -> Activity;
