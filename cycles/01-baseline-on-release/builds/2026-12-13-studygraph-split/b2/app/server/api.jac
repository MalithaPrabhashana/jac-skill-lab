import random;
import re;
import threading;
import from datetime { date, timedelta }
import from stdjac { ByError, ByEventKind, RemoteRejected, commit, latest_turns }

glob merging: threading.Lock = threading.Lock();

def friendly_error(e: Exception) -> str;

def:prot list_courses -> list[CourseInfo];

def:prot create_course(name: str) -> CourseInfo;

def:prot rename_course(course_id: str, name: str) -> CourseInfo;

def:prot delete_course(course_id: str) -> bool;

def concept_counts(c: Course) -> dict[str, int];

def:prot list_notes(course_id: str) -> list[NoteInfo];

def kind_of(ctype: str) -> str;

@accepts(
    most=20000000,
    kinds=[
        "application/pdf",
        "text/plain",
        "text/markdown",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
    ],
)
def:prot add_note(course_id: str, title: str, upload: File) -> NoteInfo;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;

def:prot get_note(course_id: str, note_id: str) -> NoteDetail;

def:prot delete_note(course_id: str, note_id: str) -> bool;

def set_stage(n: Note, status: str, progress: int, stage: str) -> Progress;

def merge_concepts(c: Course, n: Note, found: list[ExtractedConcept]) -> int;

def link_concepts(c: Course, n: Note) -> int;

def:prot process_note(course_id: str, note_id: str) -> Iterator[Progress];

def:prot get_graph(course_id: str) -> GraphData;

def:prot get_concept(course_id: str, concept_id: str) -> ConceptDetail;

def notes_sample(c: Course, most: int) -> str;

def:prot suggest_missing_links(course_id: str) -> list[LinkSuggestion];

def:prot accept_link(course_id: str, source_id: str, target_id: str, kind: str) -> bool;

def:prot remove_link(course_id: str, source_id: str, target_id: str) -> bool;

def question_of(i: int, item: QuizItem) -> QuizQuestion;

def quiz_info(q: Quiz) -> QuizInfo;

def:prot get_active_quiz(course_id: str) -> QuizInfo | None;

def source_text(k: Concept, notes: dict[str, Note], width: int) -> str;

def:prot start_quiz(course_id: str) -> QuizInfo;

def:prot answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> QuizQuestion;

def quiz_results(c: Course, q: Quiz) -> QuizResults;

def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResults;

def:prot get_quiz_results(course_id: str, quiz_id: str) -> QuizResults;

def:prot list_quizzes(course_id: str) -> list[QuizSummary];

def:prot get_chat(course_id: str) -> list[ChatEntry];

def:prot clear_chat(course_id: str) -> bool;

def pick_sources(c: Course, question: str) -> list[tuple[Note, str]];

def:prot ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece];

def streaks(active: dict[str, int]) -> tuple[int, int];

def:prot get_progress(course_id: str) -> ProgressData;

def:prot generate_summary(course_id: str) -> WeeklySummaryInfo;
