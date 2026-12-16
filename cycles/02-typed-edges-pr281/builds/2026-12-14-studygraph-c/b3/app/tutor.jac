"""The tutor chat: finds the parts of a course's notes a question is about and streams an answer that cites them."""

import re;
import from stdjac { ByError, ByEventKind, commit }

obj Passage {
    has note_id: str,
        title: str,
        text: str,
        score: float = 0.0,
        order: int = 0;
}

glob STOP: list[str] = [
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
    "have",
    "how",
    "its",
    "may",
    "who",
    "why",
    "what",
    "when",
    "where",
    "which",
    "with",
    "that",
    "this",
    "from",
    "they",
    "them",
    "then",
    "than",
    "there",
    "their",
    "these",
    "those",
    "into",
    "about",
    "does",
    "did",
    "doing",
    "your",
    "explain",
    "tell",
    "describe",
    "define",
    "between",
    "difference",
    "mean",
    "means",
    "meaning",
    "please",
    "notes",
    "note",
    "would",
    "could",
    "should",
    "will",
    "also",
    "some",
    "more",
    "most",
    "such",
    "other",
    "each",
    "only",
    "very",
    "just",
];

def terms_of(text: str) -> list[str];

def passages_of(n: Note) -> list[Passage];

def score_text(text: str, terms: list[str]) -> float;

def retrieve(c: Course, question: str, context: str) -> list[Passage];

def relevant_concepts(c: Course, question: str) -> list[ConceptBrief];

def:prot chat_history(course_id: str) -> list[ChatEntry];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, message: str, retry: bool = False) -> Iterator[ChatPiece];
