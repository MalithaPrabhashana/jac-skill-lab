import threading;
import time;
import sys;
import from stdjac { ByError, RemoteRejected, commit }

glob MOST_TEXT: int = 300000,
     course_locks: dict[str, threading.Lock] = {},
     working: set[str] = set(),
     INTERRUPTED: str = "Reading stopped before it finished. Start it again to pick it up.";

def note_card(note: Note) -> NoteCard;

def note_cards(course: Course) -> list[NoteCard];

def advance(note: Note, stage: Stage, progress: float);

def study(course: Course, note: Note);

def course_lock(course: Course) -> threading.Lock;

def map_note(course: Course, note: Note);

def fail(note: Note, why: str);

def begin(course: Course, note: Note);

def:prot list_notes(course_id: str) -> list[NoteCard];

@accepts(
    most=20000000,
    kinds=[
        "application/pdf",
        "text/plain",
        "text/markdown",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
    ],
)
def:prot add_note(course_id: str, title: str, file: File) -> NoteCard;

def:prot retry_note(course_id: str, note_id: str) -> NoteCard;

def:prot watch_notes(course_id: str) -> Iterator[list[NoteCard]];

def:prot open_note(course_id: str, note_id: str) -> NotePage;

def:prot delete_note(course_id: str, note_id: str);
