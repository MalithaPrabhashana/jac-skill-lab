"""A course's notes: uploading a file or pasting text, reading it, and processing it step by step."""

import threading;
import from stdjac { ByError, RemoteRejected, commit, remove }

glob working: set[str] = set(),
     working_lock: threading.Lock = threading.Lock();

def kind_of(ctype: str) -> str;

def is_busy(id: str) -> bool;

def:prot list_notes(course_id: str) -> list[NoteInfo];

def:prot note_text(course_id: str, note_id: str) -> str;

@accepts(
    most=20000000,
    kinds=[
        "application/pdf",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
        "text/plain",
        "text/markdown",
    ],
)
def:prot upload_note(course_id: str, title: str, upload: File) -> NoteInfo;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;

def:prot delete_note(course_id: str, note_id: str) -> bool;

def forget_note(c: Course, n: Note);

def chunks_of(text: str, most: int) -> list[str];

def merge_found(c: Course, n: Note, found: FoundSet, keys: dict[str, Concept]) -> int;

def link_found(c: Course, links: FoundLinks) -> int;

def:prot process_note(course_id: str, note_id: str) -> Iterator[Progress];
