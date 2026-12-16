"""The StudyGraph server: each user's courses, notes, concepts, quizzes, tutor chat and progress, under their own root."""

import re;
import time;
import uuid;
import random;
import threading;
import from stdjac { ByError, ByEvent, ByEventKind, Message, RemoteRejected, commit }
import from llm.contract { Part, PartKind }

node Course {
    has uid: str,
        name: str,
        description: str = "",
        created: float = 0.0,
        summary: WeeklySummary | None = None;
}

node Note {
    has uid: str,
        title: str,
        kind: str = "text",
        file: File | None = None,
        text: str = "",
        status: str = "uploaded",
        error: str = "",
        created: float = 0.0,
        size: int = 0;
}

node Concept {
    has uid: str,
        name: str,
        key: str,
        definition: str = "",
        difficulty: str = "medium",
        mastery: float = 0.0,
        reviews: int = 0,
        interval: float = 0.0,
        next_review: float = 0.0,
        last_score: float = -1.0,
        created: float = 0.0;
}

obj StoredQuestion {
    has id: str,
        concept_id: str,
        concept_name: str,
        kind: str,
        prompt: str,
        options: list[str] = [],
        answer_index: int = -1,
        model_answer: str = "",
        explanation: str = "",
        answered: bool = False,
        choice: int = -1,
        response: str = "",
        score: float = 0.0,
        feedback: str = "",
        correct_points: list[str] = [],
        missing_points: list[str] = [],
        answered_at: float = 0.0;
}

node Quiz {
    has uid: str,
        created: float = 0.0,
        finished: float = 0.0,
        status: str = "active",
        practice: bool = False,
        score: float = 0.0,
        questions: list[StoredQuestion] = [];
}

node Chat {
    has uid: str,
        turns: list[ChatTurn] = [];
}

edge HasCourse: Root --> Course {}

edge HasNote: Course --> Note {}

edge HasConcept: Course --> Concept {}

edge FromNote: Concept --> Note {}

edge HasQuiz: Course --> Quiz {}

edge HasChat: Course --> Chat {}

edge Relates: Concept --> Concept {
    has kind: str = "related_to",
        reason: str = "",
        suggested: bool = False;
}

enum Difficulty {
    EASY,
    MEDIUM,
    HARD,
}

enum LinkKind {
    IS_PREREQUISITE_FOR,
    IS_PART_OF,
    IS_RELATED_TO,
}

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty;
}

obj ConceptList {
    has concepts: list[FoundConcept];
}

obj FoundLink {
    has from_concept: str,
        relation: LinkKind,
        to_concept: str,
        reason: str = "";
}

obj DuplicatePair {
    has duplicate: str,
        keep: str;
}

obj DuplicateList {
    has pairs: list[DuplicatePair];
}

obj LinkList {
    has links: list[FoundLink];
}

enum QuestionKind {
    MULTIPLE_CHOICE,
    SHORT_ANSWER,
}

obj GenQuestion {
    has concept: str,
        kind: QuestionKind,
        prompt: str,
        options: list[str],
        correct_option: int,
        model_answer: str,
        explanation: str;
}

obj GenQuiz {
    has questions: list[GenQuestion];
}

obj Grade {
    has score: float,
        feedback: str,
        correct_points: list[str],
        missing_points: list[str];
}

obj NoteText {
    has text: str;
}

glob running: set[str] = set(),
     running_lock: threading.Lock = threading.Lock();

def new_id -> str;
def ai_reason(err: Exception) -> str;
def now -> float;
def find_course(course_id: str) -> Course;
def find_note(note_id: str) -> tuple[Course, Note];
def note_info(c: Course, n: Note) -> NoteInfo;
def course_info(c: Course) -> CourseInfo;
def clean_name(text: str, most: int) -> str;
def note_kind(ctype: str) -> str;
def concept_key(name: str) -> str;
def course_concepts(c: Course) -> list[Concept];
def find_concept(c: Course, concept_id: str) -> Concept;
def concept_info(k: Concept) -> ConceptInfo;
def link_kind_name(kind: LinkKind) -> str;
def chunks_of(text: str, size: int) -> list[str];
def merge_concepts(c: Course, n: Note, found: list[FoundConcept]) -> list[Concept];
def save_links(c: Course, found: list[FoundLink], suggested: bool) -> int;
def drop_orphans(c: Course);
def link_exists(a: Concept, b: Concept) -> bool;
def merge_duplicates(c: Course, pairs: list[DuplicatePair]) -> int;
def find_quiz(quiz_id: str) -> tuple[Course, Quiz];
def quiz_view(q: Quiz) -> QuizView;
def question_view(s: StoredQuestion) -> QuizQuestion;
def quiz_brief(q: Quiz) -> QuizBrief;
def pick_concepts(c: Course, most: int) -> tuple[list[Concept], bool];
def notes_for(concepts: list[Concept], most: int) -> str;
def schedule(k: Concept, score: float);
def summarize(c: Course, q: Quiz) -> QuizSummary;
def course_chat(c: Course) -> Chat;
def day_index(ts: float, tz_offset: int) -> int;
def day_label(index: int) -> tuple[str, str];
def bands_of(concepts: list[Concept]) -> MasteryBands;
def answered_events(c: Course) -> list[tuple[float, float, str, str]];
def chat_events(c: Course) -> list[tuple[float, str]];
def words_of(text: str) -> set[str];
def gather_sources(c: Course, question: str) -> tuple[str, list[NoteRef]];
def cited(text: str, refs: list[NoteRef]) -> list[NoteRef];
def past_messages(turns: list[ChatTurn]) -> list[Message];

def read_document(doc: File) -> NoteText by llm(max_tokens=16000, max_output_retries=2);

sem read_document = "Transcribe this student's lecture notes into clean plain text. Keep every "
    "fact, definition, formula, list and heading, in reading order. For handwriting or a "
    "whiteboard photo, read it carefully and write what it says; mark anything illegible as "
    "[illegible]. Do not add facts, summaries or commentary.";
sem read_document.doc = "The uploaded notes: a PDF, or a photo of handwritten notes or a "
    "whiteboard.";
sem NoteText.text = "The full text of the notes, as plain text with line breaks.";

def extract_concepts(title: str, notes: str, known: list[str]) -> ConceptList by llm(
    max_tokens=8000, max_output_retries=2
);

sem extract_concepts = "You are building a study knowledge graph from a student's lecture notes. "
    "Pull out every key concept a student must learn from these notes: the important terms, ideas, "
    "processes, structures, laws, people or formulas, typically 5 to 20 per page of notes. Use "
    "only what the notes say. Each idea appears once: synonyms and abbreviations are one concept "
    "(name it by its most common name and mention the other names in the definition). Include "
    "concepts that are already known too when these notes cover them, and for those use the known "
    "name exactly (also when the notes use a synonym of it).";
sem extract_concepts.title = "The title of the notes.";
sem extract_concepts.notes = "The text of the notes (possibly one part of longer notes).";
sem extract_concepts.known = "Concept names already in this course, to reuse for the same idea.";
sem FoundConcept.name = "A short, canonical name for the concept, in Title Case, 1 to 5 words, "
    "singular.";
sem FoundConcept.definition = "A one or two sentence definition based only on the notes.";
sem FoundConcept.difficulty = "How hard the concept is for a student meeting it for the first time.";
sem Difficulty.EASY = "A basic term or fact.";
sem Difficulty.MEDIUM = "Needs some understanding of other ideas.";
sem Difficulty.HARD = "Abstract, multi-step or easily confused.";

def find_links(concepts: list[str], focus: list[str], notes: str) -> LinkList by llm(
    max_tokens=6000, max_output_retries=2
);

sem find_links = "Find how these study concepts relate, using the notes as evidence. Each link "
    "reads as a sentence: from_concept relation to_concept, e.g. 'Glycolysis' is_part_of 'Cellular "
    "Respiration'. Use only names from the concept list, written exactly as listed, and each link "
    "must involve at least one concept from the focus list. Prefer precise relations (is_part_of, "
    "is_prerequisite_for) over is_related_to, and do not link everything to everything: about 1 to "
    "2 links per focus concept.";
sem find_links.concepts = "Every concept name in the course.";
sem find_links.focus = "The concepts just added, which need links.";
sem find_links.notes = "The notes the focus concepts came from.";
sem FoundLink.from_concept = "The subject of the sentence, exactly as named in the list.";
sem FoundLink.relation = "How from_concept relates to to_concept.";
sem FoundLink.to_concept = "The object of the sentence, exactly as named in the list.";
sem FoundLink.reason = "A short phrase explaining the relation.";
sem LinkKind.IS_PREREQUISITE_FOR = "from_concept must be understood before to_concept, e.g. 'Atom' "
    "is_prerequisite_for 'Chemical Bond'.";
sem LinkKind.IS_PART_OF = "from_concept is a component, stage, member or subtype of the bigger "
    "to_concept, e.g. 'Nucleus' is_part_of 'Eukaryotic Cell', 'Glycolysis' is_part_of 'Cellular "
    "Respiration'.";
sem LinkKind.IS_RELATED_TO = "The two are closely connected but neither is a prerequisite for or "
    "part of the other.";

def find_duplicates(concepts: list[str]) -> DuplicateList by llm(
    max_tokens=3000, max_output_retries=2
);

sem find_duplicates = "These are concept names from one course's knowledge graph, each followed by "
    "its definition. Find pairs that name exactly the same idea: synonyms, abbreviations, spelling "
    "or plural variants, alternative names (e.g. 'Krebs Cycle' and 'Citric Acid Cycle'). Never "
    "pair concepts that are only related, opposite, or where one is part or a kind of the other. "
    "Return an empty list when there are none.";
sem find_duplicates.concepts = "Concept names, each as 'Name: definition'.";
sem DuplicatePair.duplicate = "The name to merge away, exactly as listed.";
sem DuplicatePair.keep = "The name to keep (the more common one), exactly as listed.";

def suggest_missing_links(concepts: list[str], existing: list[str], notes: str) -> LinkList by llm(
    max_tokens=4000, max_output_retries=2
);

sem suggest_missing_links = "A student's concept map may be missing links. Suggest up to 8 "
    "important links between the listed concepts that are not already in the existing links, "
    "supported by the notes. Use the concept names exactly as listed. Return an empty list if "
    "nothing important is missing.";
sem suggest_missing_links.concepts = "Every concept name in the course, with its definition after "
    "a colon.";
sem suggest_missing_links.existing = "Links already in the map, as 'from -> relation -> to'.";
sem suggest_missing_links.notes = "Excerpts of the student's notes.";

def write_quiz(concepts: list[str], notes: str) -> GenQuiz by llm(
    max_tokens=9000, max_output_retries=2
);

sem write_quiz = "Write a study quiz for a student, based only on their own notes. Write exactly "
    "one question per listed concept, in the listed order, about 60% multiple choice and 40% short "
    "answer (prefer short answer for processes and explanations). Every fact a question tests and "
    "every correct answer must come from the notes; do not test anything the notes do not say. "
    "Questions must be answerable without seeing the notes and must not give the answer away.";
sem write_quiz.concepts = "The concepts to test, each as 'Name: definition'.";
sem write_quiz.notes = "The student's notes the concepts come from.";
sem GenQuestion.concept = "The name of the concept tested, exactly as listed before the colon (the "
    "name only, without the definition).";
sem GenQuestion.kind = "The kind of question.";
sem GenQuestion.prompt = "The question, one or two sentences.";
sem GenQuestion.options = "For multiple choice: 4 short answer options, exactly one correct, with "
    "plausible wrong ones. Empty for short answer.";
sem GenQuestion.correct_option = "For multiple choice: the index (0-3) of the correct option. -1 "
    "for short answer.";
sem GenQuestion.model_answer = "A complete correct answer in one to three sentences, taken from "
    "the notes.";
sem GenQuestion.explanation = "Why the answer is right, citing what the notes say, in one or two "
    "sentences.";

def grade_answer(question: str, model_answer: str, notes: str, student_answer: str) -> Grade by llm(
    max_tokens=2000, max_output_retries=2
);

sem grade_answer = "Grade a student's short answer fairly against the model answer and the notes. "
    "Judge meaning, not wording or spelling. Give partial credit for partly correct answers. Speak "
    "to the student directly and kindly in the feedback: say what was right and what was missing "
    "or wrong. An empty or 'I don't know' answer scores 0.";
sem grade_answer.question = "The question that was asked.";
sem grade_answer.model_answer = "A complete correct answer.";
sem grade_answer.notes = "The relevant part of the student's notes.";
sem grade_answer.student_answer = "What the student wrote.";
sem Grade.score = "A score from 0.0 (wrong or empty) to 1.0 (fully correct).";
sem Grade.feedback = "One to three sentences of feedback to the student.";
sem Grade.correct_points = "The key points the student got right (may be empty).";
sem Grade.missing_points = "Key points that were missing or wrong (may be empty).";

obj StudyReport {
    has overview: str,
        strong_areas: list[str],
        weak_areas: list[str],
        next_steps: list[str];
}

def weekly_report(course: str, concepts: str, activity: str) -> StudyReport by llm(
    max_tokens=3000, max_output_retries=2
);

sem weekly_report = "Write a short, encouraging weekly study summary for a student, based ONLY on "
    "the mastery data and the past week's activity given. Mastery is 0-100%; 'not reviewed yet' "
    "means the student has never been quizzed on it. Name concepts exactly as listed. Be specific "
    "and honest: if the student did little this week, say so kindly.";
sem weekly_report.course = "The course name.";
sem weekly_report.concepts = "Every concept in the course with mastery, number of reviews, last "
    "score, difficulty and whether it is due for review.";
sem weekly_report.activity = "What the student did in the last 7 days: quizzes, scores per "
    "concept, and questions asked to the tutor.";
sem StudyReport.overview = "Two or three sentences on how the week went and where the student "
    "stands, speaking to the student as 'you'.";
sem StudyReport.strong_areas = "Up to 4 short points on concepts the student knows well, with why. "
    "Only concepts with mastery of 60% or more count as strong; empty if there are none yet.";
sem StudyReport.weak_areas = "Up to 4 short points on concepts or topics that need work, with why.";
sem StudyReport.next_steps = "3 to 5 concrete next actions in priority order, e.g. which concepts "
    "to quiz or ask the tutor about, and which links between concepts to revisit.";

def tutor(
    question: str, sources: str, concepts: str, history: list[Message]
) -> Iterator[ByEvent] by llm(conversation=history, max_tokens=2500);

sem tutor = "You are a friendly, patient study tutor. Answer the student's question using ONLY the "
    "numbered sources from their own notes and the concept list. Cite the source of every fact "
    "with its number in square brackets right after the sentence, like [1] or [2][3]. If the "
    "sources do not contain the answer, begin your reply with exactly \"Your notes don't cover "
    "this.\" and then, in one or two sentences without any citations, name the related topics they "
    "do cover; never answer from outside knowledge, and never invent citations. Explain clearly in "
    "short paragraphs or bullet lists, using **bold** for key terms. Keep answers under about 250 "
    "words unless the student asks for more.";
sem tutor.question = "The student's question.";
sem tutor.sources = "Numbered excerpts of the student's notes, each headed [n] with the note's "
    "title.";
sem tutor.concepts = "Concepts from the student's notes with short definitions, for background.";

def:prot list_courses -> list[CourseInfo];
def:prot get_course(course_id: str) -> CourseInfo;
def:prot create_course(name: str, description: str = "") -> CourseInfo;
def:prot update_course(course_id: str, name: str, description: str = "") -> CourseInfo;
def:prot delete_course(course_id: str) -> Outcome;

def:prot list_notes(course_id: str) -> list[NoteInfo];
def:prot get_note(note_id: str) -> NoteDetail;
def:prot delete_note(note_id: str) -> Outcome;
def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;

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
def:prot add_note(course_id: str, upload: File, title: str = "") -> NoteInfo;

def:prot process_note(note_id: str) -> Iterator[Progress];

def:prot get_graph(course_id: str) -> GraphView;

def:prot quiz_home(course_id: str) -> QuizHome;
def:prot start_quiz(course_id: str) -> QuizStart;
def:prot answer_question(
    quiz_id: str, question_id: str, choice: int = -1, response: str = ""
) -> QuizQuestion;
def:prot finish_quiz(quiz_id: str) -> QuizSummary;
def:prot quiz_summary(quiz_id: str) -> QuizSummary;
def:prot abandon_quiz(quiz_id: str) -> Outcome;

def:prot tutor_state(course_id: str) -> TutorState;
def:prot ask_tutor(course_id: str, question: str, retry: bool = False) -> Iterator[ChatPiece];
def:prot clear_chat(course_id: str) -> Outcome;
def:prot progress(course_id: str, tz_offset: int = 0) -> ProgressView;
def:prot weekly_summary(course_id: str, tz_offset: int = 0) -> WeeklySummary;
def:prot suggest_links(course_id: str) -> LinkSuggestions;
def:prot add_link(course_id: str, source: str, target: str, kind: str) -> Outcome;
def:prot remove_link(course_id: str, source: str, target: str) -> Outcome;
