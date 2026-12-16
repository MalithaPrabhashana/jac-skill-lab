"""A course's concept graph: merging extracted concepts, linking them, and the concept map's endpoints."""

import re;
import from stdjac { ByError, RemoteRejected }

def norm_name(name: str) -> str;

def level_name(l: Level) -> str;

def relation_name(r: Relation) -> str;

def by_key(c: Course) -> dict[str, Concept];

def split_text(text: str, most: int = 12000) -> list[str];

def ingest(c: Course, n: Note, drafts: list[ConceptDraft]) -> list[str];

def briefs(c: Course) -> list[ConceptBrief];

def has_link(a: Concept, b: Concept) -> bool;

def save_links(c: Course, drafts: list[LinkDraft], suggested: bool = False) -> int;

def link_concepts(c: Course, focus: list[str]) -> int;

def find_concept(c: Course, concept_id: str) -> Concept;

def:prot concept_map(course_id: str) -> MapData;

def:prot concept_detail(course_id: str, concept_id: str) -> ConceptDetail;

def:prot suggest_missing_links(course_id: str) -> list[LinkSuggestion];

def:prot add_link(course_id: str, source_id: str, target_id: str, kind: str) -> MapLink;

def:prot remove_link(course_id: str, source_id: str, target_id: str) -> bool;
