"""The tutor chat: finding the note excerpts a question needs, streaming a grounded answer with citations, history."""

import math;
import re;
import from stdjac { ByError, ByEventKind, Message, commit, latest_turns }

glob STOP: set[str] = {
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
    "him",
    "his",
    "how",
    "its",
    "may",
    "new",
    "now",
    "old",
    "see",
    "two",
    "way",
    "who",
    "did",
    "get",
    "let",
    "say",
    "she",
    "too",
    "use",
    "what",
    "when",
    "where",
    "which",
    "why",
    "with",
    "this",
    "that",
    "these",
    "those",
    "from",
    "into",
    "about",
    "does",
    "explain",
    "tell",
    "describe",
    "mean",
    "means",
    "between",
    "difference",
    "like",
    "they",
    "them",
    "then",
    "than",
    "there",
    "their",
    "will",
    "would",
    "could",
    "should",
    "your",
    "my",
    "me",
    "is",
    "it",
    "of",
    "to",
    "in",
    "on",
    "a",
    "an",
    "be",
    "do",
    "notes",
    "note",
    "please",
    "give",
    "some",
    "more",
    "also",
    "just",
    "work",
    "works",
    "happen",
};

obj Chunk {
    has title: str,
        text: str,
        score: float = 0.0;
}

def tokens(text: str) -> list[str];

def chunk_notes(c: Course) -> list[Chunk];

def retrieve(c: Course, question: str, previous: str) -> list[Chunk];

def concept_lines(c: Course, question: str) -> str;

def cited(answer: str, titles: list[str]) -> list[str];

def:prot chat_history(course_id: str) -> list[ChatEntry];

def:prot tutor_starters(course_id: str) -> list[str];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece];
