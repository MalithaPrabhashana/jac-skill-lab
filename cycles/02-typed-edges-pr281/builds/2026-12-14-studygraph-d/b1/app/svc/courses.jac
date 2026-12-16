"""The endpoints for a user's courses and the notes in them: create, list, upload, read, delete.

Uploading or pasting a note starts its processing at once (see svc.ingest); the page then
watches it with `watch_note`."""

import time;
import from stdjac { RemoteRejected, remove }

def:prot list_courses -> list[CourseInfo];
def:prot get_course(course_id: str) -> CourseInfo;
def:prot create_course(name: str, description: str = "") -> CourseInfo;
def:prot update_course(course_id: str, name: str, description: str = "") -> CourseInfo;
def:prot delete_course(course_id: str) -> bool;
def:prot list_notes(course_id: str) -> list[NoteInfo];
def:prot get_note(course_id: str, note_id: str) -> NoteDetail;
def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;

@accepts(
    most=25000000,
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
def:prot upload_note(course_id: str, title: str, upload: File) -> NoteInfo;

def:prot retry_note(course_id: str, note_id: str) -> NoteInfo;
def:prot delete_note(course_id: str, note_id: str) -> bool;
def:prot watch_note(course_id: str, note_id: str) -> Iterator[Progress];
def clean_name(name: str, what: str, most: int) -> str;
def drop_concept(c: Concept);
