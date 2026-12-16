"""The tutor chat: finding the passages of a course's notes that answer a question, and streaming the answer."""

import re;
import time;
import from stdjac { ByEventKind, RemoteRejected, commit }

glob STOP: list[str] = [
    "the",
    "and",
    "for",
    "are",
    "was",
    "what",
    "why",
    "how",
    "does",
    "did",
    "can",
    "with",
    "that",
    "this",
    "from",
    "into",
    "about",
    "which",
    "when",
    "where",
    "who",
    "whom",
    "explain",
    "tell",
    "describe",
    "define",
    "difference",
    "between",
    "please",
    "you",
    "your",
    "they",
    "their",
    "there",
    "have",
    "has",
    "had",
    "its",
    "not",
    "but",
    "use",
    "used",
    "using",
    "give",
    "example",
    "examples",
    "mean",
    "means",
    "meaning",
    "is",
    "of",
    "in",
    "on",
    "to",
    "a",
    "an",
    "it",
    "be",
    "do",
    "my",
    "me",
    "notes",
    "note",
    "lecture",
];

glob PASSAGE_CHARS: int = 900;

glob MOST_PASSAGES: int = 7;

obj Chunk {
    has note_id: str,
        title: str,
        text: str,
        score: float = 0.0;
}

def terms_of(text: str) -> list[str];

def chunks_of(n: Note) -> list[Chunk];

def find_passages(course: Course, question: str, extra: str) -> list[Chunk];

def find_concepts(course: Course, question: str) -> list[ConceptBrief];

def chat_log(course: Course) -> ChatLog;

def refs_for(course: Course, ids: list[str]) -> list[NoteRef];

def message_of(course: Course, t: ChatTurn) -> ChatMessage;

def:prot chat_history(course_id: str) -> list[ChatMessage];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, question: str, retry: bool = False) -> Iterator[ChatPiece];
