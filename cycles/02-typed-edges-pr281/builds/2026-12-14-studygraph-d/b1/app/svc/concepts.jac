"""The concept map's endpoints: every concept and link of a course, one concept's details, and AI-suggested links."""

import from stdjac { ByError, RemoteRejected }

glob KINDS: list[str] = ["prerequisite_of", "part_of", "related_to"];

def:prot concept_map(course_id: str) -> ConceptMap;
def:prot concept_detail(course_id: str, concept_id: str) -> ConceptDetail;
def:prot suggest_missing_links(course_id: str) -> SuggestReply;
def:prot add_link(course_id: str, source_id: str, target_id: str, kind: str) -> bool;
def:prot remove_link(course_id: str, source_id: str, target_id: str) -> bool;
def links_of(course: Course) -> list[LinkInfo];
