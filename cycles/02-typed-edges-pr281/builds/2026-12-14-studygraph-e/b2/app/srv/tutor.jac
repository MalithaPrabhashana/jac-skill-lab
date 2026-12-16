"""The tutor chat: answers grounded in a course's notes, streamed as written, citing notes, with the history kept."""

import re;
import from llm.contract { Part, PartKind }
import from stdjac { RemoteRejected, ByError, ByEvent, ByEventKind, Message, commit, remove }

glob STOP: set[str] = set([
    "what",
    "which",
    "when",
    "where",
    "does",
    "that",
    "this",
    "with",
    "from",
    "about",
    "have",
    "there",
    "their",
    "they",
    "your",
    "explain",
    "describe",
    "tell",
    "between",
    "difference",
    "into",
    "would",
    "could",
    "should",
    "how",
    "why",
    "the",
    "and",
    "are",
    "for",
    "you",
    "can",
    "its",
]);

def msg_view(m: ChatMsg, titles: dict[str, str]) -> ChatView;

def note_titles(c: Course) -> dict[str, str];

def messages_of(c: Course) -> list[ChatMsg];

def terms_of(text: str) -> set[str];

def relevant_chunks(c: Course, query: str, budget: int = 12000) -> list[NoteChunk];

def cited_ids(c: Course, answer: str) -> list[str];

def history_of(msgs: list[ChatMsg]) -> list[Message];

def:prot chat_history(course_id: str) -> list[ChatView];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece];
