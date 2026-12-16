"""The kept graph: each user's courses, notes, concepts, quizzes and chat, and lookups that stay inside the caller's root."""

import time;
import from stdjac { RemoteRejected }

node Profile {
    has days: list[str] = [];
}

node Course {
    has name: str,
        created: float = 0.0,
        summary_json: str = "",
        summary_at: float = 0.0;
}

node Note {
    has title: str,
        kind: str = "text",
        text: str = "",
        file: File | None = None,
        status: str = "processing",
        error: str = "",
        stage: str = "",
        created: float = 0.0;
}

node Concept {
    has name: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        interval_days: float = 0.0,
        due: float = 0.0,
        reviews: int = 0,
        last_score: float = -1.0,
        created: float = 0.0;
}

obj QuizItem {
    has concept_id: str,
        concept_name: str,
        kind: str,
        prompt: str,
        options: list[str] = [],
        answer_index: int = -1,
        model_answer: str = "",
        explanation: str = "",
        excerpts: list[str] = [],
        answered: bool = False,
        your_answer: str = "",
        score: float = 0.0,
        right: str = "",
        missing: str = "",
        feedback: str = "",
        mastery: float = 0.0,
        next_review: float = 0.0;
}

node Quiz {
    has created: float = 0.0,
        finished: float = 0.0,
        due_count: int = 0,
        items: list[QuizItem] = [];
}

obj ChatTurn {
    has role: str,
        text: str,
        citations: list[str] = [],
        created: float = 0.0;
}

node Chat {
    has turns: list[ChatTurn] = [];
}

edge HasNote: Course --> Note {}

edge HasChat: Course --> Chat {}

edge HasQuiz: Course --> Quiz {}

edge HasConcept: Course --> Concept {}

edge FromNote: Concept --> Note {}

edge Relates: Concept --> Concept {
    has kind: str = "related_to",
        suggested: bool = False;
}

def now -> float;

def my_courses -> list[Course];

def my_course(course_id: str) -> Course;

def course_note(course: Course, note_id: str) -> Note;

def course_concept(course: Course, concept_id: str) -> Concept;

def profile -> Profile;

def today -> str;

def mark_studied;

def note_view(n: Note) -> NoteView;

def course_view(c: Course) -> CourseView;
