import random;
import from datetime { datetime, date, timedelta }
import from stdjac { RemoteRejected, ByError, ByEvent, ByEventKind, commit, remove }

node Course {
    has name: str,
        created: str,
        summary: WeeklySummary | None = None;
}

node Note {
    has title: str,
        kind: str,
        created: str,
        doc: File | None = None,
        ctype: str = "text/plain",
        text: str = "",
        status: str = "queued",
        error: str = "";
}

node Concept {
    has name: str,
        key: str,
        definition: str,
        difficulty: str = "medium",
        mastery: float = 0.0,
        interval_days: float = 0.0,
        due: str = "",
        reviews: int = 0,
        last_score: float = -1.0,
        last_reviewed: str = "",
        source_notes: list[str] = [];
}

obj QuizItem {
    has concept_id: str,
        concept: str,
        kind: str,
        prompt: str,
        choices: list[str] = [],
        correct_index: int = -1,
        expected: str = "",
        explanation: str = "",
        excerpt: str = "",
        answered: bool = False,
        answer: str = "",
        score: float = 0.0,
        feedback: str = "",
        right_points: str = "",
        missing_points: str = "";
}

node QuizRun {
    has created: str,
        items: list[QuizItem] = [],
        finished: bool = False,
        finished_at: str = "",
        score: float = 0.0,
        results: list[ConceptResult] = [];
}

node ChatLog {
    has messages: list[ChatMsg] = [];
}

edge Rel: Concept --> Concept {
    has kind: str,
        suggested: bool = False,
        reason: str = "";
}

def now_iso -> str;
def today -> str;
def owned_course(course_id: str) -> Course;
def owned_note(course: Course, note_id: str) -> Note;
def course_info(course: Course) -> CourseInfo;
def note_info(course: Course, note: Note) -> NoteInfo;
def friendly_error(e: Exception) -> str;
def read_note_text(note: Note) -> str;
def concept_key(name: str) -> str;
def owned_concept(course: Course, concept_id: str) -> Concept;
def concept_info(c: Concept) -> ConceptInfo;
def course_concepts(course: Course) -> list[Concept];
def brief_of(c: Concept) -> ConceptBrief;
def merge_concepts(course: Course, note: Note) -> list[Concept];
def link_concepts(course: Course, focus: list[Concept]);
def add_rel(a: Concept, b: Concept, kind: str, suggested: bool, reason: str) -> bool;
def has_rel(a: Concept, b: Concept) -> bool;
def drop_note_from_concepts(course: Course, note_id: str);
def excerpt_for(course: Course, c: Concept, most: int) -> str;
def is_due(c: Concept) -> bool;
def owned_quiz(course: Course, quiz_id: str) -> QuizRun;
def question_view(i: int, q: QuizItem) -> QuestionView;
def quiz_view(run: QuizRun) -> QuizView;
def review_next(course: Course) -> list[ConceptInfo];
def schedule(c: Concept, score: float) -> ConceptResult;
def chat_log(course: Course) -> ChatLog;
def words_of(text: str) -> set[str];
def note_chunks(course: Course) -> list[NoteChunk];
def relevant_chunks(course: Course, query: str, most: int) -> list[NoteChunk];
def cited_notes(answer: str, titles: list[str]) -> list[str];
def study_days -> set[str];
def streaks(days: set[str]) -> tuple[int, int];
def course_mastery(course: Course) -> CourseMastery;

def:prot list_courses -> list[CourseInfo];
def:prot get_course(course_id: str) -> CourseInfo;
def:prot create_course(name: str) -> CourseInfo;
def:prot rename_course(course_id: str, name: str) -> CourseInfo;
def:prot delete_course(course_id: str) -> bool;

def:prot list_notes(course_id: str) -> list[NoteInfo];
def:prot get_note(course_id: str, note_id: str) -> NoteDetail;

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
def:prot upload_note(course_id: str, title: str, doc: File) -> NoteInfo;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;
def:prot delete_note(course_id: str, note_id: str) -> bool;
def:prot process_note(course_id: str, note_id: str) -> Iterator[Progress];

def:prot concept_map(course_id: str) -> ConceptMap;
def:prot concept_detail(course_id: str, concept_id: str) -> ConceptDetail;
def:prot suggest_links(course_id: str) -> list[LinkSuggestion];
def:prot add_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkInfo;
def:prot delete_link(course_id: str, source_id: str, target_id: str) -> bool;

def:prot quiz_home(course_id: str) -> QuizHome;
def:prot start_quiz(course_id: str, practice: bool) -> QuizView;
def:prot answer_question(course_id: str, quiz_id: str, index: int, answer: str) -> QuestionView;
def:prot finish_quiz(course_id: str, quiz_id: str) -> QuizResult;
def:prot quiz_result(course_id: str, quiz_id: str) -> QuizResult;
def:prot abandon_quiz(course_id: str, quiz_id: str) -> bool;

def:prot chat_history(course_id: str) -> list[ChatMsg];
def:prot ask_tutor(course_id: str, message: str) -> Iterator[ChatPiece];
def:prot clear_chat(course_id: str) -> bool;

def:prot progress(course_id: str) -> ProgressReport;
def:prot weekly_summary(course_id: str, refresh: bool) -> WeeklySummary;
