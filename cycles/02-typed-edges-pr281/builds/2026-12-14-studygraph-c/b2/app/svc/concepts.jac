"""A course's concepts and the links between them: merging what notes yield, the concept map and AI link suggestions."""

import from stdjac { ByError, RemoteRejected }

def relation_kind(relation: Relation) -> str;

def course_links(course: Course) -> list[Link];

def linked(a: Concept, b: Concept) -> bool;

def link_lines(course: Course) -> list[str];

def briefs(course: Course) -> list[ConceptBrief];

def link_info(link: Link) -> LinkInfo;

def merge_drafts(course: Course, note: Note, drafts: list[ConceptDraft]) -> list[Concept];

def save_links(course: Course, drafts: list[LinkDraft], suggested: bool) -> int;

def link_new_concepts(course: Course, fresh: list[Concept]) -> int;

def:prot concept_map(course_id: str) -> ConceptMap;

def:prot concept_detail(course_id: str, concept_id: str) -> ConceptDetail;

def:prot suggest_missing_links(course_id: str) -> SuggestResult;

def:prot add_link(course_id: str, source_id: str, target_id: str, kind: str) -> LinkInfo;

def:prot delete_link(course_id: str, link_id: str) -> bool;
