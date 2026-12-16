"""The graph each student keeps under their own root: courses, notes, concepts, links, quizzes, chat and activity."""

import time;
import from stdjac { RemoteRejected }

node Profile {
    has activity: list[float] = [];
}

node Course {
    has name: str,
        created: float;
}

node Note {
    has title: str,
        kind: str,
        created: float,
        text: str = "",
        status: str = "queued",
        stage: str = "",
        error: str = "",
        file: File | None = None;
}

node Concept {
    has name: str,
        key: str,
        definition: str,
        difficulty: str,
        created: float,
        mastery: float = 0.0,
        ease: float = 2.5,
        interval: float = 0.0,
        reps: int = 0,
        reviews: int = 0,
        next_review: float = 0.0,
        last_review: float = 0.0;
}

obj QuizItem {
    has kind: str,
        prompt: str,
        concept_id: str,
        concept_name: str,
        options: list[str] = [],
        answer_index: int = -1,
        answer: str = "",
        explanation: str = "",
        response: str = "",
        answered: bool = False,
        score: float = 0.0,
        feedback: str = "",
        right_points: list[str] = [],
        missing_points: list[str] = [],
        mastery_before: float = 0.0,
        mastery_after: float = 0.0;
}

node Quiz {
    has created: float,
        items: list[QuizItem] = [],
        extra: bool = False,
        finished: bool = False,
        finished_at: float = 0.0,
        score: float = 0.0;
}

node ChatMsg {
    has role: str,
        text: str,
        created: float,
        cites: list[Citation] = [];
}

node Summary {
    has generated: float,
        overview: str,
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

edge HasNote: Course --> Note {}

edge HasConcept: Course --> Concept {}

edge FromNote: Concept --> Note {}

edge Link: Concept --> Concept {
    has kind: str,
        suggested: bool = False;
}

edge HasQuiz: Course --> Quiz {}

edge HasMsg: Course --> ChatMsg {}

edge HasSummary: Course --> Summary {}

def now -> float;

def concept_key(name: str) -> str;

def profile -> Profile;

def record_activity;

def my_course(course_id: str) -> Course;

def my_note(course: Course, note_id: str) -> Note;

def my_concept(course: Course, concept_id: str) -> Concept;

def course_info(course: Course) -> CourseInfo;

def note_info(note: Note) -> NoteInfo;

def concept_info(concept: Concept) -> ConceptInfo;

def course_concepts(course: Course) -> list[Concept];

def course_notes(course: Course) -> list[Note];
