"""The tutor chat of a course: answers streamed from the student's own notes, with citations and a kept history."""

import from stdjac { ByError, ByEventKind, commit, remove }

glob STOP: set[str] = {
    "what",
    "which",
    "when",
    "where",
    "does",
    "that",
    "this",
    "with",
    "from",
    "have",
    "about",
    "your",
    "into",
    "they",
    "them",
    "there",
    "their",
    "explain",
    "tell",
    "would",
    "could",
    "should",
    "between",
    "difference",
    "mean",
    "means",
};

def words_of(text: str) -> list[str];

def relevant_sources(course: Course, query: str, budget: int) -> list[NoteSource];

def note_markers(course: Course) -> dict[str, Note];

def turn_of(msg: ChatMsg) -> ChatTurn;

def course_messages(course: Course) -> list[ChatMsg];

def:prot chat_history(course_id: str) -> list[ChatTurn];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece];
