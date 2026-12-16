import threading;
import time;
import from stdjac { ByError, ByEnd, ByEventKind, RemoteRejected, commit }

glob at_work: dict[str, str] = {},
     gate: threading.Lock = threading.Lock(),
     PART: int = 9000,
     ROUNDS: int = 10;

def claim(course_id: str, note_id: str) -> bool;

def release(course_id: str);

def reading(course_id: str) -> str;

def note_card(n: Note) -> NoteCard;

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

def:prot list_notes(course_id: str) -> list[NoteCard];

def:prot open_note(course_id: str, note_id: str) -> NoteText;

def:prot delete_note(course_id: str, note_id: str);

def:prot process_note(course_id: str, note_id: str) -> Iterator[Progress];

def study(course: Course, note: Note) -> Iterator[Progress];

def read_pages(note: Note) -> Iterator[Progress];

def weave(course: Course, note: Note);
