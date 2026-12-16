import re;
import time;
import from stdjac { ByError, ByEventKind, RemoteRejected }

glob BUDGET: int = 24000;

def turn_card(t: Turn) -> TurnCard;

def single_cites(answer: str) -> str;

def cites_in(answer: str, titles: list[Cite]) -> list[Cite];

def:prot chat(course_id: str) -> list[TurnCard];

def:prot ask(course_id: str, question: str) -> TurnCard;

def:prot answer_turn(course_id: str, turn_id: str) -> Iterator[Piece];
