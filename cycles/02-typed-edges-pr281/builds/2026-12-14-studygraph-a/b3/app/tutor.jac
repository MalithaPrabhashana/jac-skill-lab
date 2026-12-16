"""The tutor: a chat per course that answers only from the student's notes, streams its answer and cites the notes used."""

import math;
import from stdjac { ByError, ByEventKind, Message, RemoteRejected, commit, latest_turns }

node Chat {
    has history: list[Message] = [],
        turns: list[ChatTurn] = [];
}

obj Passage {
    has note_id: str,
        note_title: str,
        text: str,
        score: float = 0.0;
}

glob MARKER: str = "NOT_IN_NOTES:";

def:prot chat_history(course_id: str) -> list[ChatTurn];
def:prot clear_chat(course_id: str) -> bool;
def:prot ask_tutor(course_id: str, question: str) -> Iterator[ChatPiece];
def my_chat(c: Course) -> Chat;
def words_of(text: str) -> list[str];
def passages_of(c: Course) -> list[Passage];
def best_passages(c: Course, question: str, most: int) -> list[Passage];
def cited(text: str, sources: list[Passage]) -> list[Citation];
