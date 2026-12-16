"""StudyGraph's server: each user's courses, notes, concepts, quizzes and chats, kept under their own root."""

import datetime;
import math;
import re;
import from stdjac { ByError, ByEventKind, RemoteRejected, commit, remove }

node Course {
    has name: str,
        created: str = "";
}

node Note {
    has title: str,
        source: str = "text",
        doc: File | None = None,
        text: str = "",
        status: str = "new",
        error: str = "",
        created: str = "";
}

node Concept {
    has name: str,
        key: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        streak: int = 0,
        interval: int = 0,
        due: str = "",
        last_reviewed: str = "",
        created: str = "";
}

edge HasNote: Course --> Note {}

edge HasConcept: Course --> Concept {}

edge FromNote: Concept --> Note {}

node Quiz {
    has created: str = "",
        finished: str = "",
        status: str = "active",
        score: float = 0.0,
        note: str = "";
}

node Question {
    has idx: int,
        kind: str,
        prompt: str,
        options: list[str] = [],
        answer_index: int = -1,
        model_answer: str = "",
        explanation: str = "",
        answered: bool = False,
        response: str = "",
        score: float = 0.0,
        feedback: str = "",
        got_right: list[str] = [],
        missing: list[str] = [],
        answered_at: str = "";
}

obj TurnRecord {
    has role: str,
        text: str,
        cite_ids: list[str] = [],
        covered: bool = True,
        at: str = "";
}

node ChatLog {
    has turns: list[TurnRecord] = [];
}

edge HasChat: Course --> ChatLog {}

edge HasQuiz: Course --> Quiz {}

edge Asks: Quiz --> Question {}

edge Tests: Question --> Concept {}

edge Relates: Concept --> Concept {
    has kind: str = "related_to",
        reason: str = "";
}

glob KIND_NAMES: dict[str, str] = {
    "PREREQUISITE_OF": "prerequisite_of",
    "PART_OF": "part_of",
    "RELATED_TO": "related_to",
};

def now_stamp -> str;

def today -> str;

def ai_problem(e: Exception) -> str;

def find_course(course_id: str) -> Course;

def find_note(course: Course, note_id: str) -> Note;

def find_concept(course: Course, concept_id: str) -> Concept;

def concept_key(name: str) -> str;

def is_due(c: Concept, on: str) -> bool;

def concept_view(c: Concept) -> ConceptView;

def course_view(c: Course) -> CourseView;

def note_view(n: Note) -> NoteView;

def clean_name(name: str, what: str) -> str;

def chunks_of(text: str, most: int) -> list[str];

def excerpt_for(text: str, name: str) -> str;

def has_link(a: Concept, b: Concept) -> bool;

def link_view(e: Relates, a: Concept, b: Concept) -> LinkView;

def by_name(course: Course) -> dict[str, Concept];

def briefs(course: Course) -> list[ConceptBrief];

def add_links(course: Course, found: list[FoundLink]) -> int;

def merge_concept(course: Course, note: Note, f: FoundConcept) -> Concept | None;

def drop_orphans(course: Course, note: Note, keep: set[str]);

def:prot list_courses -> list[CourseView];

def:prot create_course(name: str) -> CourseView;

def:prot rename_course(course_id: str, name: str) -> CourseView;

def:prot delete_course(course_id: str) -> bool;

def:prot list_notes(course_id: str) -> list[NoteView];

def:prot note_body(course_id: str, note_id: str) -> NoteBody;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteView;

@accepts(
    most=20000000,
    kinds=[
        "text/plain",
        "text/markdown",
        "application/pdf",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
    ],
)
def:prot upload_note(course_id: str, title: str, doc: File) -> NoteView;

def:prot delete_note(course_id: str, note_id: str) -> bool;

def:prot process_note(course_id: str, note_id: str) -> Iterator[Step];

def:prot concept_map(course_id: str) -> MapData;

def:prot concept_detail(course_id: str, concept_id: str) -> ConceptDetail;

def:prot suggest_missing_links(course_id: str) -> list[LinkSuggestion];

def:prot add_link(
    course_id: str, source_id: str, target_id: str, kind: str, reason: str = ""
) -> LinkView;

def:prot remove_link(course_id: str, source_id: str, target_id: str) -> bool;

def find_quiz(course: Course, quiz_id: str) -> Quiz;

def questions_of(z: Quiz) -> list[Question];

def question_view(q: Question) -> QuestionView;

def quiz_view(z: Quiz) -> QuizView;

def quiz_summary(z: Quiz) -> QuizSummary;

def concept_excerpts(k: Concept, most: int) -> str;

def apply_review(k: Concept, score: float);

def active_quiz(course: Course) -> Quiz | None;

def:prot quiz_home(course_id: str) -> QuizHome;

def:prot start_quiz(course_id: str) -> QuizView;

def:prot answer_question(
    course_id: str, quiz_id: str, question_id: str, response: str
) -> QuestionView;

def result_of(c: Course, z: Quiz) -> QuizResult;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResult;

def:prot quiz_result(course_id: str, quiz_id: str) -> QuizResult;

def:prot abandon_quiz(course_id: str, quiz_id: str) -> bool;

glob STOP: set[str] = set([
    "the",
    "a",
    "an",
    "is",
    "are",
    "was",
    "were",
    "of",
    "to",
    "in",
    "on",
    "and",
    "or",
    "for",
    "what",
    "how",
    "why",
    "does",
    "do",
    "did",
    "with",
    "that",
    "this",
    "it",
    "its",
    "be",
    "as",
    "by",
    "can",
    "about",
    "explain",
    "me",
    "my",
    "i",
    "you",
    "which",
    "who",
    "when",
    "where",
    "tell",
    "notes",
    "from",
    "at",
    "into",
    "than",
    "then",
]);

def words_of(text: str) -> list[str];

def stem(w: str) -> str;

obj Chunk {
    has note_id: str,
        note: str,
        text: str;
}

def chunks_for(course: Course) -> list[Chunk];

def retrieve(course: Course, query: str, most: int) -> list[Chunk];

def chat_of(course: Course) -> ChatLog;

def turn_view(course: Course, t: TurnRecord) -> ChatTurnView;

def:prot chat_history(course_id: str) -> list[ChatTurnView];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, message: str) -> Iterator[ChatPiece];

node SummaryRecord {
    has week_of: str = "",
        generated: str = "",
        overview: str = "",
        strong: list[str] = [],
        weak: list[str] = [],
        next_steps: list[str] = [];
}

edge HasSummary: Course --> SummaryRecord {}

def week_start(day: str) -> str;

def course_days(c: Course) -> set[str];

def streaks(days: set[str], on: str) -> tuple[int, int];

def course_progress(c: Course) -> CourseProgress;

def summary_view(r: SummaryRecord) -> WeeklySummary;

def answered_in(c: Course) -> list[Question];

def honest_strength(item: str, concepts: list[Concept]) -> str;

def:prot progress(course_id: str) -> ProgressView;

def:prot weekly_report(course_id: str, refresh: bool = False) -> WeeklySummary;
