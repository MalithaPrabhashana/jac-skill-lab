"""A course's concept graph: merging extracted concepts, linking them, the map, concept details and link suggestions."""

import from stdjac { RemoteRejected, ByError }

def kind_name(k: RelationKind) -> str;

def concept_view(k: Concept) -> ConceptView;

def course_concepts(course: Course) -> list[Concept];

def chunks_of(text: str, size: int = 12000) -> list[str];

def linked_to_note(k: Concept, note: Note) -> bool;

def ingest_concepts(course: Course, note: Note, found: list[FoundConcept]) -> list[Concept];

def has_link(a: Concept, b: Concept) -> bool;

def link_relations(course: Course, rels: list[FoundRelation], suggested: bool) -> int;

def brief(k: Concept) -> ConceptBrief;

def known_names(course: Course) -> list[str];

def relate_note(course: Course, note: Note, touched: list[Concept]) -> int;

def links_of(course: Course) -> list[LinkView];

def:prot concept_map(course_id: str) -> MapView;

def:prot concept_detail(course_id: str, concept_id: str) -> ConceptDetail;

def:prot suggest_links(course_id: str) -> list[LinkSuggestion];

def:prot add_link(course_id: str, source_id: str, target_id: str, kind: str) -> MapView;
