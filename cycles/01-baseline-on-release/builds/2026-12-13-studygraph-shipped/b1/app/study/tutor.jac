import re;
import time;
import from stdjac { ByError, ByEventKind, ByTool, RemoteRejected, commit, remove }

glob WHOLE_NOTES: int = 40000;

def exchange_view(exchange: Exchange) -> ExchangeView;

def citations(exchange: Exchange) -> list[Citation];

def passages_of(notes: list[Note]) -> list[Passage];

def talk_so_far(course: Course) -> list[Turn];

def tidy_citations(answer: str, most: int) -> tuple[str, list[int]];

def starters(course: Course) -> list[str];

def:prot open_chat(course_id: str) -> ChatView;

def:prot clear_chat(course_id: str);

def:prot ask_tutor(course_id: str, question: str, retry_id: str = "") -> Iterator[Piece];
