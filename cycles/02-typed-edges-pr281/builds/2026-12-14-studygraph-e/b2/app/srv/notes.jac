"""A course's notes: uploading files or pasted text, reading them into text with progress, listing and deleting them."""

import from stdjac { RemoteRejected, ByError, commit, remove }

glob STALE_SECONDS: float = 180.0;

def note_view(n: Note) -> NoteView;

def kind_of(ctype: str) -> str;

def:prot list_notes(course_id: str) -> list[NoteView];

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
def:prot add_note(course_id: str, title: str, upload: File) -> NoteView;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteView;

def:prot note_text(course_id: str, note_id: str) -> str;

def:prot delete_note(course_id: str, note_id: str) -> bool;

def mark(n: Note, stage: str, percent: int) -> ProgressStep;

def read_into_text(n: Note) -> str;

def friendly(e: Exception) -> str;

def:prot process_note(course_id: str, note_id: str) -> Iterator[ProgressStep];
