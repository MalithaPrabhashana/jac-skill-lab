import time;
import from stdjac { RemoteRejected, ByError, ByEventKind, commit }

glob writing: set[str] = set(),
     MOST_TEXT: int = 24000;

def turn_view(t: Turn) -> TurnView;

def chosen_passages(notes: list[Note], about: str) -> list[Passage];

def chosen_concepts(c: Course, notes: list[Note], about: str) -> list[KnownConcept];

def:prot list_turns(course: str) -> list[TurnView];

def:prot ask_tutor(course: str, question: str, again: str) -> Iterator[TutorPiece];
