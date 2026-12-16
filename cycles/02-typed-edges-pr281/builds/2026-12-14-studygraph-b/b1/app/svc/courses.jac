"""Courses and their notes: creating and listing them, uploading notes, and reading each note into text."""

import from stdjac { ByError, RemoteRejected, commit }

glob MAX_NOTE_CHARS: int = 200000;

def:prot list_courses -> list[CourseView];

def:prot create_course(name: str) -> CourseView;

def:prot rename_course(course_id: str, name: str) -> CourseView;

def:prot delete_course(course_id: str) -> bool;

def:prot get_course(course_id: str) -> CourseView;

def:prot list_notes(course_id: str) -> list[NoteView];

def:prot get_note(course_id: str, note_id: str) -> NoteDetail;

@accepts(
    most=20000000, kinds=["application/pdf", "image/png", "image/jpeg", "image/webp", "image/gif"]
)
def:prot add_note(course_id: str, title: str, text: str, file: File | None = None) -> NoteView;

def:prot delete_note(course_id: str, note_id: str) -> bool;

def read_note(n: Note) -> str;

def:prot process_note(course_id: str, note_id: str) -> Iterator[Step];
