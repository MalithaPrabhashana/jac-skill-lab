"""StudyGraph's server: each user's courses, notes, concepts, quizzes and chats, kept under their own root.

Every endpoint is `:prot`, so it runs for a signed-in caller on that caller's `root`. Anything looked up by id is
checked to hang off the caller's own courses before it is used, so one user never reaches another's data.
"""

import re;
import time;
import threading;
import from stdjac { ByError, ByEventKind, RemoteRejected, commit, jobj, remove }

node Profile {
    has days: dict[str, int] = {};
}

node Course {
    has name: str,
        created: float = 0.0,
        summary: SummaryInfo | None = None;
}

node Note {
    has title: str,
        kind: str = "text",
        status: str = "uploaded",
        error: str = "",
        text: str = "",
        created: float = 0.0,
        source: File | None = None;
}

node Concept {
    has name: str,
        key: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        streak: int = 0,
        interval: float = 0.0,
        due: float = 0.0,
        last_review: float = 0.0,
        created: float = 0.0;
}

obj QuizItem {
    has concept_id: str,
        concept: str,
        kind: str,
        prompt: str,
        choices: list[str] = [],
        answer_index: int = -1,
        model_answer: str = "",
        explanation: str = "",
        excerpt: str = "",
        answered: bool = False,
        answer: str = "",
        score: float = 0.0,
        right: str = "",
        missing: str = "",
        feedback: str = "";
}

node Quiz {
    has created: float = 0.0,
        finished: float = 0.0,
        practice: bool = False,
        items: list[QuizItem] = [];
}

node Chat {
    has turns: list[ChatTurn] = [];
}

edge Holds: Course --> Note {}

edge Covers: Course --> Concept {}

edge Teaches: Note --> Concept {}

edge Link: Concept --> Concept {
    has kind: str = "related_to",
        suggested: bool = False;
}

edge Took: Course --> Quiz {}

edge Talks: Course --> Chat {}

glob running: set[str] = set(),
     running_lock: threading.Lock = threading.Lock();

glob STOP_WORDS: set[str] = {
    "the",
    "and",
    "for",
    "are",
    "but",
    "not",
    "you",
    "all",
    "any",
    "can",
    "had",
    "her",
    "was",
    "one",
    "our",
    "out",
    "has",
    "have",
    "how",
    "what",
    "when",
    "where",
    "which",
    "who",
    "why",
    "with",
    "this",
    "that",
    "from",
    "they",
    "them",
    "then",
    "than",
    "there",
    "their",
    "into",
    "does",
    "did",
    "about",
    "would",
    "could",
    "should",
    "will",
    "your",
    "its",
    "also",
    "some",
    "more",
    "most",
    "such",
    "only",
    "explain",
    "tell",
    "describe",
    "mean",
    "means",
    "define",
    "between",
    "difference",
};

def now -> float;

def day_of(t: float) -> str;

def level_of(mastery: float) -> str;

def key_of(name: str) -> str;

def mark_active;

def owned(course: Course) -> bool;

def my_course(course_id: str) -> Course;

def course_of_note(note: Note) -> Course;

def my_note(note_id: str) -> Note;

def course_of_concept(concept: Concept) -> Course;

def my_concept(concept_id: str) -> Concept;

def my_quiz(quiz_id: str) -> Quiz;

def course_info(course: Course) -> CourseInfo;

def note_info(note: Note) -> NoteInfo;

def concept_info(c: Concept) -> ConceptInfo;

def kind_of_type(ctype: str) -> str;

def fail_note(note: Note, message: str) -> Progress;

def friendly(e: ByError) -> str;

def merge_concepts(course: Course, note: Note, found: list[FoundConcept]) -> list[Concept];

def has_link(a: Concept, b: Concept) -> bool;

def link_kind_name(kind: LinkKind) -> str;

def briefs_of(concepts: list[Concept]) -> list[ConceptBrief];

def add_links(course: Course, links: list[FoundLink], suggested: bool) -> int;

def excerpt_for(c: Concept, most: int = 1400) -> str;

def question_view(index: int, it: QuizItem) -> QuestionView;

def grade_view(index: int, it: QuizItem, mastery: float) -> GradeView;

def review_concept(c: Concept, score: float);

def chat_of(course: Course) -> Chat;

def terms_of(text: str) -> list[str];

def chunks_of(text: str, size: int = 900) -> list[str];

def gather_context(course: Course, question: str) -> str;

def sources_in(course: Course, answer: str) -> list[NoteRef];

def streak_of(days: dict[str, int]) -> int;

def remove_concept(c: Concept);

def:prot list_courses -> list[CourseInfo];

def:prot create_course(name: str) -> CourseInfo;

def:prot rename_course(course_id: str, name: str) -> CourseInfo;

def:prot delete_course(course_id: str) -> bool;

def:prot list_notes(course_id: str) -> list[NoteInfo];

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;

@accepts(
    most=20000000,
    kinds=[
        "application/pdf",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
        "text/plain",
        "text/markdown",
    ],
)
def:prot add_file_note(course_id: str, title: str, upload: File) -> NoteInfo;

def:prot get_note(note_id: str) -> NoteDetail;

def:prot rename_note(note_id: str, title: str) -> NoteInfo;

def:prot delete_note(note_id: str) -> bool;

def:prot process_note(note_id: str) -> Iterator[Progress];

def:prot concept_map(course_id: str) -> ConceptMap;

def:prot concept_detail(concept_id: str) -> ConceptDetail;

def:prot suggest_missing_links(course_id: str) -> SuggestResult;

def:prot accept_link(source_id: str, target_id: str, kind: str) -> LinkInfo;

def:prot start_quiz(course_id: str) -> QuizStart;

def:prot answer_question(quiz_id: str, index: int, answer: str) -> GradeView;

def:prot finish_quiz(quiz_id: str) -> QuizResult;

def:prot chat_history(course_id: str) -> list[ChatTurn];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece];

def:prot progress(course_id: str) -> ProgressInfo;

def:prot weekly_summary(course_id: str) -> SummaryResult;

def:prot quiz_status(course_id: str) -> QuizStatus;
