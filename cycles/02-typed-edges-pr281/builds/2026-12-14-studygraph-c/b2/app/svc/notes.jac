"""A course's notes: uploading PDFs, text and images, reading them with progress, and removing them."""

import from stdjac { ByError, RemoteRejected, commit, remove }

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
def:prot add_note(course_id: str, title: str, upload: File) -> NoteInfo;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;

def:prot list_notes(course_id: str) -> list[NoteInfo];

def:prot note_text(course_id: str, note_id: str) -> NoteText;

def:prot delete_note(course_id: str, note_id: str) -> bool;

def:prot process_note(course_id: str, note_id: str) -> Iterator[ProcessStep];

def note_kind(ctype: str) -> str;

def clean_title(title: str) -> str;

def read_note(note: Note) -> str;

def split_text(text: str, size: int) -> list[str];
