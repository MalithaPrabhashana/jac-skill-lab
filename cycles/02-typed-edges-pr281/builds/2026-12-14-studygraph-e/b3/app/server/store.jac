"""Each student's graph: courses, notes, concepts, links, quizzes and chats, and the lookups that keep it private."""

import from datetime { date, datetime, timedelta }
import from stdjac { Message, RemoteRejected }

node Profile {
    has days: list[str] = [];
}

node Course {
    has name: str,
        made: str = "";
}

node Note {
    has title: str,
        kind: str,
        doc: File | None = None,
        text: str = "",
        status: str = "pending",
        stage: str = "",
        error: str = "",
        made: str = "";
}

node Concept {
    has name: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        interval: int = 0,
        due: str = "",
        reviews: int = 0,
        last_score: float = -1.0,
        made: str = "";
}

node Quiz {
    has made: str,
        status: str = "active",
        score: float = 0.0,
        finished: str = "";
}

node Question {
    has n: int,
        kind: str,
        prompt: str,
        options: list[str] = [],
        answer_index: int = -1,
        ideal: str = "",
        explanation: str = "",
        answered: bool = False,
        given: str = "",
        score: float = 0.0,
        feedback: str = "",
        day: str = "";
}

node Chat {
    has history: list[Message] = [],
        turns: list[ChatTurn] = [];
}

node Report {
    has made: str,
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
        why: str = "";
}

edge HasQuiz: Course --> Quiz {}

edge Asks: Quiz --> Question {}

edge Tests: Question --> Concept {}

edge HasChat: Course --> Chat {}

edge HasReport: Course --> Report {}

def today -> str;

def now_stamp -> str;

def days_from_today(n: int) -> str;

def my_course(course_id: str) -> Course;

def course_notes(c: Course) -> list[Note];

def course_concepts(c: Course) -> list[Concept];

def find_note(c: Course, note_id: str) -> Note;

def find_concept(c: Course, concept_id: str) -> Concept;

def norm_name(name: str) -> str;

def touch_activity;

def active_days -> list[str];

def is_due(k: Concept) -> bool;

def concept_node(k: Concept) -> ConceptNode;

def note_info(n: Note) -> NoteInfo;

def course_info(c: Course) -> CourseInfo;

def review(k: Concept, score: float);
