"""The graph each student keeps: courses, notes, concepts, links and quizzes, reached only from the caller's own root."""

import from datetime { datetime, timedelta, timezone }
import from stdjac { RemoteRejected, remove }

node Course {
    has name: str,
        created: str;
}

node Note {
    has title: str,
        kind: str,
        created: str,
        file: File | None = None,
        text: str = "",
        status: str = "queued",
        stage: str = "",
        progress: int = 0,
        error: str = "";
}

node Concept {
    has name: str,
        key: str,
        definition: str,
        difficulty: str = "medium",
        created: str = "",
        mastery: float = 0.0,
        reviews: int = 0,
        streak: int = 0,
        ease: float = 2.5,
        interval: float = 0.0,
        due: str = "",
        last_score: float = -1.0,
        last_review: str = "";
}

edge Relates: Concept --> Concept {
    has kind: str,
        reason: str = "";
}

edge FoundIn: Concept --> Note {
    has count: int = 1;
}

obj QuizItem {
    has concept_id: str,
        concept_name: str,
        kind: str,
        question: str,
        choices: list[str] = [],
        answer_index: int = -1,
        model_answer: str = "",
        explanation: str = "",
        answered: bool = False,
        given: str = "",
        score: float = 0.0,
        feedback: str = "",
        right_points: list[str] = [],
        missing_points: list[str] = [],
        mastery: float = 0.0,
        next_due: str = "";
}

node QuizSession {
    has started: str,
        items: list[QuizItem] = [],
        finished: str = "",
        score: float = 0.0,
        due_count: int = 0,
        practice_count: int = 0;
}

node Profile {
    has days: list[str] = [];
}

node WeeklyNote {
    has generated: str,
        headline: str,
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

def now_iso -> str;
def today -> str;
def my_courses -> list[Course];
def my_course(id: str) -> Course;
def course_notes(c: Course) -> list[Note];
def my_note(c: Course, id: str) -> Note;
def note_view(n: Note) -> NoteView;
def course_view(c: Course) -> CourseView;
def concept_key(name: str) -> str;
def course_concepts(c: Course) -> list[Concept];
def my_concept(c: Course, id: str) -> Concept;
def find_concept(c: Course, name: str) -> Concept | None;
def merge_concept(
    c: Course, source: Note, name: str, definition: str, difficulty: str, same_as: str
) -> Concept;
def link_by_name(c: Course, source: str, target: str, kind: str, reason: str) -> bool;
def link_concepts(a: Concept, b: Concept, kind: str, reason: str) -> bool;
def unlink_concepts(a: Concept, b: Concept, kind: str) -> bool;
def drop_orphans(c: Course) -> int;
def concept_node(k: Concept) -> ConceptNode;
def course_links(c: Course) -> list[ConceptLink];
def course_graph(c: Course) -> ConceptGraph;
def link_lines(c: Course) -> list[str];
def days_from_today(days: int) -> str;
def is_due(k: Concept) -> bool;
def review(k: Concept, score: float);
def concept_excerpt(k: Concept, most: int) -> str;
def mark_active;
def local_day(iso: str) -> str;
def my_profile -> Profile;
