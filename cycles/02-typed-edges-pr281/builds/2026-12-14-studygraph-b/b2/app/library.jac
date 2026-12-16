"""The student's courses and notes: making and removing them, uploading notes, and reading them with progress."""

import re;
import from stdjac { ByError, RemoteRejected, commit, remove }

glob running: set[str] = set();

def note_view(n: Note) -> NoteView;

def course_view(c: Course) -> CourseView;

def clean_name(name: str, what: str) -> str;

def friendly_error(e: Exception) -> str;

def:prot list_courses -> list[CourseView];

def:prot get_course(course_id: str) -> CourseView;

def:prot create_course(name: str) -> CourseView;

def:prot rename_course(course_id: str, name: str) -> CourseView;

def:prot delete_course(course_id: str) -> bool;

def:prot list_notes(course_id: str) -> list[NoteView];

def:prot read_note(course_id: str, note_id: str) -> NoteBody;

@accepts(
    most=20000000, kinds=["application/pdf", "image/png", "image/jpeg", "image/webp", "image/gif"]
)
def:prot add_note(course_id: str, title: str, upload: File) -> NoteView;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteView;

def:prot delete_note(course_id: str, note_id: str) -> bool;

def read_into_text(n: Note);

def:prot process_note(course_id: str, note_id: str) -> Iterator[Progress];
