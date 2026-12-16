"""The tutor chat: finding the passages of a course's notes a question needs, streaming grounded answers, and the history."""

import re;
import from stdjac { ByError, ByEventKind }

glob STOP: list[str] = [
    "the",
    "and",
    "for",
    "are",
    "was",
    "were",
    "what",
    "which",
    "who",
    "whom",
    "this",
    "that",
    "these",
    "those",
    "with",
    "from",
    "into",
    "about",
    "does",
    "did",
    "how",
    "why",
    "when",
    "where",
    "can",
    "could",
    "would",
    "should",
    "will",
    "has",
    "have",
    "had",
    "not",
    "but",
    "you",
    "your",
    "they",
    "their",
    "them",
    "its",
    "his",
    "her",
    "our",
    "out",
    "any",
    "all",
    "some",
    "more",
    "most",
    "such",
    "than",
    "then",
    "there",
    "here",
    "also",
    "very",
    "just",
    "explain",
    "describe",
    "tell",
    "please",
    "mean",
    "means",
    "define",
    "between",
    "difference",
    "notes",
    "note",
    "lecture",
    "give",
    "example",
    "examples",
    "simply",
    "simple",
    "again",
    "more",
];

glob PIECE_CHARS: int = 1100;

def words_of(text: str) -> list[str];

def pieces_of(text: str) -> list[str];

def find_sources(course: Course, question: str, previous: str) -> list[Source];

def course_chat(course: Course) -> Chat;

def citations_in(text: str, titles: list[str]) -> list[str];

def:prot tutor_home(course_id: str) -> TutorHome;

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, message: str) -> Iterator[ChatPiece];
