"""A course's concept map: its concepts and links, AI-suggested missing links, and adding or removing links."""

import from stdjac { ByError, RemoteRejected }

glob KINDS: list[str] = ["prerequisite of", "part of", "related to"];

def:prot concept_map(course_id: str) -> ConceptMap;

def:prot suggest_links(course_id: str) -> Suggestions;

def:prot add_link(course_id: str, source: str, target: str, kind: str) -> bool;

def:prot remove_link(course_id: str, source: str, target: str) -> bool;
