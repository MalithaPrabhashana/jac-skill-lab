"""The notes a student uploads into a course, and reading each one into text with progress as it goes."""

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
def:prot upload_note(course_id: str, title: str, file: File) -> NoteView;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteView;
def:prot list_notes(course_id: str) -> list[NoteView];
def:prot read_note(course_id: str, note_id: str) -> NoteText;
def:prot delete_note(course_id: str, note_id: str) -> bool;
def:prot process_note(course_id: str, note_id: str) -> Iterator[Progress];
def kind_of(ctype: str) -> str;
def clean_title(title: str) -> str;
def read_text(n: Note) -> str;
def step(n: Note, stage: str, progress: int) -> NoteView;
def split_text(text: str, size: int) -> list[str];
