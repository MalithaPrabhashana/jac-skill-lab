import re;
import secrets;
import from datetime { date, datetime, timedelta, timezone }
import from stdjac { Message, RemoteRejected }

node Course {
    has id: str,
        name: str,
        created: str,
        summary: WeeklySummaryInfo = WeeklySummaryInfo();
}

node Note {
    has id: str,
        title: str,
        kind: str = "text",
        status: str = "queued",
        progress: int = 0,
        stage: str = "",
        error: str = "",
        created: str = "",
        text: str = "",
        file: File | None = None,
        ctype: str = "",
        size: int = 0;
}

node Concept {
    has id: str,
        name: str,
        key: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        ease: float = 2.5,
        interval: int = 0,
        reps: int = 0,
        due: str = "",
        reviews: int = 0,
        last_score: float = -1.0,
        source_ids: list[str] = [];
}

edge Relates: Concept --> Concept {
    has kind: str = "related_to";
}

obj QuizItem {
    has concept_id: str = "",
        concept_name: str = "",
        kind: str = "mcq",
        prompt: str = "",
        choices: list[str] = [],
        answer_index: int = 0,
        model_answer: str = "",
        explanation: str = "",
        source_excerpt: str = "",
        answered: bool = False,
        result: QuestionResult = QuestionResult();
}

node Quiz {
    has id: str,
        created: str = "",
        status: str = "active",
        items: list[QuizItem] = [],
        score: float = 0.0,
        finished: str = "";
}

node Chat {
    has history: list[Message] = [],
        entries: list[ChatEntry] = [];
}

node StudyLog {
    has quizzes: dict[str, int] = {},
        answers: dict[str, int] = {},
        active: dict[str, int] = {};
}

def new_id -> str;

def today -> str;

def now_iso -> str;

def days_from_today(n: int) -> str;

def norm_key(name: str) -> str;

def find_course(course_id: str) -> Course;

def course_notes(c: Course) -> list[Note];

def course_concepts(c: Course) -> list[Concept];

def course_quizzes(c: Course) -> list[Quiz];

def find_note(c: Course, note_id: str) -> Note;

def find_concept(c: Course, concept_id: str) -> Concept;

def find_quiz(c: Course, quiz_id: str) -> Quiz;

def course_chat(c: Course) -> Chat;

def study_log -> StudyLog;

def log_activity(what: str);

def relations_of(k: Concept) -> list[tuple[Relates, Concept]];

def has_relation(a: Concept, b: Concept) -> bool;

def add_relation(a: Concept, b: Concept, kind: str) -> bool;

def mastery_band(m: float, reviews: int) -> str;

def apply_review(k: Concept, score: float);

def is_due(k: Concept) -> bool;

def note_refs(ids: list[str], notes: dict[str, Note]) -> list[NoteRef];

def notes_by_id(c: Course) -> dict[str, Note];

def concept_info(k: Concept, notes: dict[str, Note]) -> ConceptInfo;

def note_info(n: Note, course_id: str, concept_count: int) -> NoteInfo;

def course_info(c: Course) -> CourseInfo;

def chunk_text(text: str, size: int) -> list[str];

def words_of(text: str) -> list[str];

def excerpt_for(text: str, term: str, width: int) -> str;
