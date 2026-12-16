"""The tutor chat: finding the parts of a student's notes a question needs, a streamed answer that cites them, and history."""

import re;
import math;
import from stdjac { ByError, ByEventKind, commit }

glob STOP: list[str] = [
    "the",
    "and",
    "for",
    "are",
    "but",
    "not",
    "you",
    "your",
    "with",
    "what",
    "why",
    "how",
    "does",
    "this",
    "that",
    "from",
    "they",
    "them",
    "have",
    "has",
    "was",
    "were",
    "which",
    "when",
    "where",
    "who",
    "whom",
    "can",
    "could",
    "would",
    "should",
    "into",
    "about",
    "explain",
    "tell",
    "give",
    "mean",
    "means",
    "between",
    "their",
    "there",
    "these",
    "those",
    "than",
    "then",
    "its",
    "also",
    "please",
    "some",
    "any",
    "all",
    "more",
    "most",
    "other",
    "such",
    "only",
    "same",
    "will",
    "just",
    "like",
    "make",
    "made",
    "do",
    "is",
    "it",
    "of",
    "to",
    "in",
    "on",
    "a",
    "an",
    "be",
    "as",
    "or",
    "by",
    "at",
    "me",
    "my",
    "i",
];

def my_chat(c: Course) -> Chat;

def terms(text: str) -> list[str];

def chunks_of(n: Note) -> list[str];

def retrieve(c: Course, question: str, context: str) -> list[Excerpt];

def related_concepts(c: Course, question: str) -> list[ConceptBrief];

def cited(text: str, titles: list[str]) -> list[str];

def:prot chat_history(course_id: str) -> list[ChatEntry];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece];
