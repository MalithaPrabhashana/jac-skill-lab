"""A course's notes: uploading them, reading them, and turning them into linked concepts, with progress as it goes."""

import from stdjac { ByError, commit }

glob TEXT_KINDS: list[str] = ["text/plain", "text/markdown", "text/csv"],
     IMAGE_KINDS: list[str] = ["image/png", "image/jpeg", "image/webp", "image/gif"];

def kind_of(ctype: str) -> str;

def title_from(filename: str) -> str;

def generic_title(title: str) -> bool;

def failure_text(e: Exception) -> str;

def save_concepts(c: Course, n: Note, found: list[NewConcept]) -> list[Concept];

def linked(a: Concept, b: Concept) -> bool;

def relation_text(r: Relation) -> str;

def add_link(c: Course, source: str, target: str, r: Relation) -> bool;

def brief(k: Concept) -> ConceptBrief;

def pipeline(c: Course, n: Note, filename: str) -> Iterator[Progress];

def:prot list_notes(course_id: str) -> list[NoteInfo];

def:prot get_note(course_id: str, note_id: str) -> NoteDetail;

@accepts(
    most=20000000,
    kinds=[
        "application/pdf",
        "text/plain",
        "text/markdown",
        "text/csv",
        "image/png",
        "image/jpeg",
        "image/webp",
        "image/gif",
    ],
)
def:prot upload_note(course_id: str, document: File, filename: str) -> Iterator[Progress];

def:prot add_text_note(course_id: str, title: str, text: str) -> Iterator[Progress];

def:prot process_note(course_id: str, note_id: str) -> Iterator[Progress];

def:prot rename_note(course_id: str, note_id: str, title: str) -> NoteInfo;

def:prot delete_note(course_id: str, note_id: str) -> bool;
