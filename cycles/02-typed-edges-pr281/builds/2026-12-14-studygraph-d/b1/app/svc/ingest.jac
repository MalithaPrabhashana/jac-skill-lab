"""Processing a note in the background: read it, extract concepts, merge duplicates, link them.

Each note is processed on a thread of its own, which works on the uploader's root and commits
after each stage, so a page that is closed or reloaded loses nothing: the note's `status`,
`stage` and `percent` say how far it got, and a note left half done by a restart is marked
failed with a retry."""

import io;
import threading;
import from pypdf { PdfReader }
import from stdjac { ByError, commit }

glob running: set[str] = set(),
     guard: threading.Lock = threading.Lock();

def is_running(note: Note) -> bool;
def settle_interrupted(note: Note);
def start_processing(course: Course, note: Note);
def process(course: Course, note: Note);
def stage(note: Note, label: str, percent: int);
def read_text(note: Note) -> str;
def pdf_text(doc: File) -> str;
def chunks_of(text: str, size: int) -> list[str];
def merge_concepts(course: Course, note: Note, found: list[FoundConcept]) -> list[Concept];
def link_concepts(course: Course, added: list[Concept], excerpt: str) -> int;
def add_relation(a: Concept, b: Concept, kind: str) -> bool;
def relation_kind(kind: RelationKind) -> str;
def brief(c: Concept) -> ConceptBrief;
def friendly_error(e: Exception) -> str;
