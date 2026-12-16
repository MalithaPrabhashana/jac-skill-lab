"""The course's knowledge graph: merging the concepts read from notes, the map the page draws, and its links."""

import re;
import from stdjac { ByError, RemoteRejected }

glob CHUNK: int = 16000;

glob KINDS: list[str] = ["prerequisite_of", "part_of", "related_to"];

obj MergeResult {
    has added: int = 0,
        merged: int = 0,
        links: int = 0;
}

def kind_name(kind: LinkKind) -> str;

def difficulty_name(level: Difficulty) -> str;

def pieces_of(text: str) -> list[str];

def extract_from(course: Course, note: Note) -> Extraction;

def link_exists(a: Concept, b: Concept, kind: str) -> bool;

def connect(a: Concept, b: Concept, kind: str, suggested: bool) -> bool;

def mentions(text: str, name: str) -> bool;

def merge_extraction(course: Course, note: Note, found: Extraction) -> MergeResult;

def node_view(c: Concept) -> ConceptNode;

def link_view(e: Relates, source: Concept) -> LinkView;

def:prot concept_map(course_id: str) -> ConceptMap;

def:prot suggest_missing_links(course_id: str) -> list[LinkSuggestion];

def:prot add_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkView | None;

def:prot remove_link(course_id: str, link_id: str) -> bool;
