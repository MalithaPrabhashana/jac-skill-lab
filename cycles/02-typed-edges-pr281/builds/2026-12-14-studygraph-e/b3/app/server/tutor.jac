"""The tutor chat: answers grounded in a course's own notes, with citations, streamed and kept per course."""

import from stdjac { ByError, ByEventKind, RemoteRejected, commit }

glob STOP: set[str] = {
    "the",
    "and",
    "for",
    "are",
    "but",
    "not",
    "you",
    "your",
    "with",
    "that",
    "this",
    "what",
    "which",
    "when",
    "where",
    "who",
    "why",
    "how",
    "does",
    "did",
    "was",
    "were",
    "can",
    "could",
    "would",
    "should",
    "about",
    "from",
    "into",
    "than",
    "then",
    "them",
    "they",
    "their",
    "there",
    "these",
    "those",
    "have",
    "has",
    "had",
    "its",
    "also",
    "just",
    "more",
    "most",
    "some",
    "any",
    "all",
    "explain",
    "tell",
    "please",
    "mean",
    "means",
    "between",
    "difference",
    "describe",
    "give",
    "example",
    "notes",
    "note",
    "according",
    "say",
    "says",
    "again",
    "simpler",
    "simply",
    "other",
    "use",
    "used",
    "using",
    "is",
    "of",
    "to",
    "in",
    "on",
    "a",
    "an",
    "it",
    "be",
    "by",
    "or",
    "as",
    "at",
    "do",
    "me",
    "my",
    "i",
    "we",
    "our",
    "so",
    "if",
    "no",
    "yes",
};

obj Passage {
    has note: Note,
        text: str,
        words: set[str];
}

def stems(text: str) -> set[str];

def passages(c: Course, size: int = 1100) -> list[Passage];

def best_passages(pool: list[Passage], query: set[str], most: int = 7) -> list[Passage];

def chat_of(c: Course) -> Chat;

def past_turns(turns: list[ChatTurn], most: int = 6000) -> str;

def cite_text(text: str, labels: list[str]) -> str;

def cited_notes(text: str, chosen: list[Passage]) -> list[NoteRef];

def:prot chat_history(course_id: str) -> list[ChatTurn];

def:prot clear_chat(course_id: str) -> bool;

def:prot ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece];
