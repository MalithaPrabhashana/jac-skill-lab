"""What StudyGraph keeps for each student under their own root: courses, notes, concepts, quizzes, chat and activity."""

import uuid;
import from datetime { datetime, timezone }
import from stdjac { RemoteRejected }

node Course {
    has id: str,
        name: str,
        created: str;
}

node Note {
    has id: str,
        title: str,
        kind: str,
        created: str,
        status: str = "pending",
        error: str = "",
        text: str = "",
        doc: File | None = None;
}

node Concept {
    has id: str,
        name: str,
        definition: str,
        difficulty: str = "medium",
        created: str = "",
        mastery: float = 0.0,
        reviews: int = 0,
        interval_days: float = 0.0,
        next_review: str = "",
        last_score: float = -1.0;
}

edge Mentions: Note --> Concept {}

edge Relates: Concept --> Concept {
    has kind: str = "related to",
        suggested: bool = False;
}

node Activity {
    has at: str,
        kind: str,
        detail: str = "",
        score: float = -1.0;
}

obj QuizItem {
    has concept_id: str,
        concept: str,
        kind: str,
        question: str,
        choices: list[str] = [],
        answer_index: int = -1,
        ideal_answer: str = "",
        answered: bool = False,
        response: str = "",
        score: float = 0.0,
        feedback: str = "",
        correct_points: list[str] = [],
        missing_points: list[str] = [],
        mastery_before: float = 0.0,
        mastery_after: float = 0.0;
}

node Quiz {
    has id: str,
        created: str,
        items: list[QuizItem] = [],
        finished: bool = False,
        finished_at: str = "",
        score: float = 0.0,
        practice: bool = False;
}

node Chat {
    has entries: list[ChatEntry] = [];
}

node Summary {
    has generated: str,
        overview: str,
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

def new_id -> str;

def now_iso -> str;

def my_courses -> list[Course];

def my_course(course_id: str) -> Course;

def course_notes(c: Course) -> list[Note];

def course_concepts(c: Course) -> list[Concept];

def find_note(c: Course, note_id: str) -> Note;

def log_activity(c: Course, kind: str, detail: str = "", score: float = -1.0);

def note_view(n: Note) -> NoteView;

def is_due(k: Concept, now: str) -> bool;

def course_view(c: Course) -> CourseView;
