"""Each student's courses and the notes uploaded into them: making, renaming, listing and deleting."""

import time;
import from stdjac { RemoteRejected, remove }

def:prot list_courses -> list[CourseInfo];

def:prot create_course(name: str) -> CourseInfo;

def:prot rename_course(course_id: str, name: str) -> CourseInfo;

def:prot delete_course(course_id: str) -> bool;

def:prot list_notes(course_id: str) -> list[NoteInfo];

def:prot get_note(course_id: str, note_id: str) -> NoteDetail;

def:prot add_text_note(course_id: str, title: str, text: str) -> NoteInfo;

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
def:prot upload_note(course_id: str, title: str, upload: File) -> NoteInfo;

def:prot delete_note(course_id: str, note_id: str) -> bool;
