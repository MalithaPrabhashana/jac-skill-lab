"""The kept graph: courses, notes, concepts, quizzes and chat under each student's root, and the lookups that guard them."""

import time;
import re;
import from stdjac { RemoteRejected }

node Course {
    has name: str,
        created: float = 0.0,
        summary_json: str = "",
        summary_at: float = 0.0;
}

node Note {
    has title: str,
        kind: str = "text",
        file: File | None = None,
        text: str = "",
        status: str = "pending",
        error: str = "",
        stage: str = "",
        percent: int = 0,
        touched: float = 0.0,
        created: float = 0.0;
}

node Concept {
    has name: str,
        key: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        interval: float = 0.0,
        due: float = 0.0,
        last_score: float = -1.0,
        last_review: float = 0.0,
        created: float = 0.0;
}

node Quiz {
    has created: float = 0.0,
        finished: float = 0.0,
        status: str = "active",
        practice: bool = False;
}

node Question {
    has position: int = 0,
        kind: str = "multiple_choice",
        prompt: str = "",
        options: list[str] = [],
        correct_option: int = -1,
        model_answer: str = "",
        explanation: str = "",
        answered: bool = False,
        user_answer: str = "",
        score: float = 0.0,
        feedback: str = "",
        mastery_before: float = 0.0,
        mastery_after: float = 0.0;
}

node ChatMsg {
    has role: str,
        text: str = "",
        cites: list[str] = [],
        failed: bool = False,
        at: float = 0.0;
}

edge HasNote: Course --> Note {}

edge HasConcept: Course --> Concept {}

edge FromNote: Concept --> Note {}

edge Relates: Concept --> Concept {
    has kind: str = "related_to",
        suggested: bool = False;
}

edge HasQuiz: Course --> Quiz {}

edge Asks: Quiz --> Question {}

edge About: Question --> Concept {}

edge HasMsg: Course --> ChatMsg {}

def now -> float;

def concept_key(name: str) -> str;

def my_course(course_id: str) -> Course;

def note_of(course: Course, note_id: str) -> Note;

def concept_of(course: Course, concept_id: str) -> Concept;

def level_of(c: Concept) -> str;
