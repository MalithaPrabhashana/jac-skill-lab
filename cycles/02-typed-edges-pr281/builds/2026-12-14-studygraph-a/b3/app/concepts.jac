"""A course's concept map: the concepts and links to draw, links the AI suggests, and links the student adds or removes."""

import from stdjac { ByError, RemoteRejected }

def:prot concept_graph(course_id: str) -> ConceptGraph;
def:prot suggest_missing_links(course_id: str) -> list[LinkSuggestion];
def:prot add_link(
    course_id: str, source: str, target: str, kind: str, reason: str = ""
) -> ConceptGraph;
def:prot remove_link(course_id: str, source: str, target: str, kind: str) -> ConceptGraph;
def check_kind(kind: str) -> str;
