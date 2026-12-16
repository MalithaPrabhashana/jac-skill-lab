"""A course's concept map: the concepts and their links, one concept's details, and links the model suggests."""

import from stdjac { ByError }

obj SuggestResult {
    has suggestions: list[LinkSuggestion] = [],
        error: str = "";
}

glob KINDS: list[str] = ["prerequisite of", "part of", "related to"];

def link_infos(ks: list[Concept]) -> list[LinkInfo];

def:prot get_graph(course_id: str) -> GraphView;

def:prot get_concept(course_id: str, concept_id: str) -> ConceptDetail;

def:prot suggest_missing_links(course_id: str) -> SuggestResult;

def:prot accept_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkInfo;

def:prot remove_link(course_id: str, source_id: str, target_id: str) -> bool;
