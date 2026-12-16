"""The tutor: finding the passages of a course's notes that answer a question, and streaming a cited answer."""

import re;
import math;
import from stdjac { ByError, ByEventKind, RemoteRejected, commit, remove }

glob STOP: set[str] = {
    "the",
    "a",
    "an",
    "and",
    "or",
    "of",
    "to",
    "in",
    "on",
    "for",
    "is",
    "are",
    "was",
    "were",
    "be",
    "it",
    "this",
    "that",
    "what",
    "which",
    "who",
    "how",
    "why",
    "when",
    "where",
    "does",
    "do",
    "did",
    "can",
    "with",
    "as",
    "by",
    "from",
    "about",
    "me",
    "my",
    "i",
    "you",
    "your",
    "explain",
    "tell",
    "please",
    "between",
    "difference",
    "its",
    "into",
    "than",
    "then",
    "there",
    "their",
    "they",
    "them",
    "so",
};

glob WHOLE: int = 24000;

def words_of(text: str) -> list[str];

def passages_of(course: Course) -> list[Passage];

def best_passages(all: list[Passage], query: str, most: int) -> list[Passage];

def squash(text: str) -> str;

def cited(answer: str, titles: list[str]) -> list[str];

def turns_of(course: Course) -> list[ChatTurn];

def turn_view(t: ChatTurn) -> ChatTurnView;

def forget_chat(course: Course);

def:prot chat_history(course_id: str) -> list[ChatTurnView];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, message: str) -> Iterator[ChatPiece];
