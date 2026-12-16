"""A course's notes: uploading files or text, reading them with progress, and listing, showing and deleting them."""

import threading;
import from stdjac { ByError, ByEventKind, RemoteRejected, commit, remove }

glob running: set[str] = set(),
     running_lock: threading.Lock = threading.Lock();

def kind_of(ctype: str) -> str;

def clean_title(title: str) -> str;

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
def:prot upload_note(course_id: str, title: str, doc: File) -> NoteInfo;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;

def:prot list_notes(course_id: str) -> list[NoteInfo];

def:prot note_detail(course_id: str, note_id: str) -> NoteDetail;

def:prot delete_note(course_id: str, note_id: str) -> bool;

def step(kind: str, message: str, percent: int) -> Step;

def:prot process_note(course_id: str, note_id: str) -> Iterator[Step];
