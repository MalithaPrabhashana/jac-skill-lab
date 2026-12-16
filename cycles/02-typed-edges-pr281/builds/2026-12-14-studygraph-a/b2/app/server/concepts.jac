"""Turning notes into concepts and links, merging duplicates, and the concept map a course shows."""

import time;
import from stdjac { RemoteRejected, commit, remove }

glob NOTE_LIMIT: int = 40000;

glob KINDS: dict[str, str] = {
    "PREREQUISITE_OF": "prerequisite_of",
    "PART_OF": "part_of",
    "RELATED_TO": "related_to",
};

def find_concept(course: Course, name: str) -> Concept | None;

def has_link(a: Concept, b: Concept) -> bool;

def brief(c: Concept) -> ConceptBrief;

def save_concepts(course: Course, note: Note, found: FoundConcepts) -> list[Concept];

def save_links(course: Course, links: FoundLinks) -> int;

def:prot process_note(course_id: str, note_id: str) -> Iterator[Progress];

def:prot get_graph(course_id: str) -> ConceptGraph;

def:prot suggest_missing_links(course_id: str) -> list[LinkSuggestion];

def:prot add_link(
    course_id: str, source: str, target: str, kind: str, reason: str = ""
) -> LinkInfo;

def:prot remove_link(course_id: str, link_id: str) -> bool;
