import math;
import re;

glob COMMON: set[str] = {
    "the",
    "in",
    "of",
    "on",
    "is",
    "it",
    "to",
    "do",
    "be",
    "or",
    "an",
    "as",
    "at",
    "by",
    "if",
    "me",
    "my",
    "and",
    "for",
    "are",
    "was",
    "what",
    "how",
    "why",
    "when",
    "where",
    "which",
    "who",
    "does",
    "did",
    "with",
    "from",
    "that",
    "this",
    "about",
    "can",
    "you",
    "explain",
    "tell",
    "its",
    "into",
    "between",
    "have",
    "has",
    "not",
    "but",
    "they",
    "there",
    "notes",
    "mean",
};

obj Passage {
    has note_number: int,
        note_title: str,
        text: str;
}

def words_of(text: str) -> list[str];

obj NoteSearch {
    has passages: list[Passage],
        bags: list[set[str]] postinit;

    def postinit;

    def ranked(query: str, most: int) -> list[Passage];

    def search_notes(query: str) -> list[Passage];
}

sem NoteSearch.search_notes = "Find more passages of the student's notes by the words in them. Use "
    "it when the passages given don't answer the question, with other words for the same idea.";
sem NoteSearch.search_notes.query = "A few key words.";
