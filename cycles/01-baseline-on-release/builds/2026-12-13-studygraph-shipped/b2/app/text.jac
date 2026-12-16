import math;
import re;

def name_key(name: str) -> str;

def name_keys(name: str) -> list[str];

def same_name(a: str, b: str) -> bool;

def pieces(text: str, most: int) -> list[str];

glob DULL: set[str] = {
    "the",
    "and",
    "for",
    "that",
    "this",
    "with",
    "what",
    "are",
    "was",
    "how",
    "why",
    "does",
    "did",
    "from",
    "which",
    "when",
    "who",
    "can",
    "you",
    "your",
    "its",
    "into",
    "about",
    "tell",
    "explain",
    "between",
    "have",
    "has",
    "not",
    "but",
    "they",
    "there",
    "than",
    "then",
    "is",
    "it",
    "of",
    "to",
    "in",
    "a",
    "an",
    "on",
    "do",
    "me",
    "my",
    "be",
    "or",
    "as",
    "at",
    "by",
    "we",
    "i",
};

def terms(text: str) -> list[str];

def rank(query: str, passages: list[str]) -> list[int];

def cited(answer: str) -> list[int];
