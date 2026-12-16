"""Concepts of a course: taking them from notes without duplicates, linking them, and the concept map's data."""

import re;
import from stdjac { ByError, RemoteRejected }

glob CHUNK_CHARS: int = 30000;

def concept_key(name: str) -> str;

def kind_name(kind: LinkKind) -> str;

def concept_view(k: Concept) -> ConceptView;

def has_link(a: Concept, b: Concept) -> bool;

def chunks_of(text: str) -> list[str];

def ingest_concepts(course: Course, n: Note) -> list[Concept];

def add_link(
    course: Course, by_name: dict[str, Concept], fl: FoundLink, suggested: bool
) -> LinkView | None;

def link_concepts(course: Course, n: Note, focus: list[Concept]) -> int;

def excerpt_for(text: str, name: str) -> str;

def:prot concept_map(course_id: str) -> ConceptMap;

def:prot concept_detail(course_id: str, concept_id: str) -> ConceptDetail;

def:prot suggest_missing_links(course_id: str) -> list[LinkView];

def:prot accept_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkView;
