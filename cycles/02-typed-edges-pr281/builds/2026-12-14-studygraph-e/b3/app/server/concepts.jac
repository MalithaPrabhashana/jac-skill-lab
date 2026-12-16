"""A course's concept map: every concept and link, one concept's details, and adding, removing or suggesting links."""

import from stdjac { ByError, RemoteRejected }

glob KINDS: list[str] = ["prerequisite_of", "part_of", "related_to"];

def:prot concept_map(course_id: str) -> ConceptMap;

def:prot concept_detail(course_id: str, concept_id: str) -> ConceptDetail;

def:prot suggest_missing_links(course_id: str) -> Suggestions;

def:prot add_link(course_id: str, source_id: str, target_id: str, kind: str) -> ConceptLink;

def:prot remove_link(course_id: str, source_id: str, target_id: str) -> bool;
