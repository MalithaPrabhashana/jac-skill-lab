"""A student's courses and the notes they upload into each, read into text as they are processed."""

import from stdjac { ByError, RemoteRejected, commit }

glob NOTE_KINDS: list[str] = [
    "text/plain",
    "text/markdown",
    "application/pdf",
    "image/png",
    "image/jpeg",
    "image/webp",
    "image/gif",
];

def:prot list_courses -> list[CourseView];

def:prot create_course(name: str) -> CourseView;

def:prot rename_course(course_id: str, name: str) -> CourseView;

def:prot delete_course(course_id: str) -> bool;

def:prot get_course(course_id: str) -> CourseView;

def:prot list_notes(course_id: str) -> list[NoteView];

def kind_of(ctype: str) -> str;

def clean_title(title: str, fallback: str) -> str;

@accepts(
    most=20000000,
    kinds=[
        "text/plain",
        "text/markdown",
        "application/pdf",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
    ],
)
def:prot upload_note(course_id: str, title: str, doc: File) -> NoteView;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteView;

def:prot get_note(course_id: str, note_id: str) -> NoteText;

def:prot delete_note(course_id: str, note_id: str) -> bool;

def read_text(n: Note) -> str;

def:prot process_note(course_id: str, note_id: str) -> Iterator[Progress];

def reading_message(n: Note) -> str;
