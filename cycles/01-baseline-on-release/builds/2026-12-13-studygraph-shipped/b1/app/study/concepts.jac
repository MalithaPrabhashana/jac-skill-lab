import re;
import time;
import from stdjac { ByError, RemoteRejected, remove }

def concept_key(name: str) -> str;

def concepts_of(course: Course) -> list[Concept];

def concept_in(course: Course, id: str) -> Concept;

def concept_named(course: Course, called: str) -> Concept | None;

def known_concepts(course: Course) -> list[KnownConcept];

def merge_concept(course: Course, note: Note, found: FoundConcept) -> Concept | None;

def linked(a: Concept, b: Concept) -> bool;

def linked_pairs(course: Course) -> list[str];

def connect(a: Concept, b: Concept, kind: Relation, why: str) -> bool;

def apply_links(course: Course, found: list[FoundLink]);

def forget_note(note: Note);

def due_now(course: Course) -> list[Concept];

def course_mastery(course: Course) -> float;

def sources(concept: Concept) -> list[Source];

def concept_card(concept: Concept) -> ConceptCard;

def:prot concept_map(course_id: str) -> ConceptMap;

def:prot suggest_links(course_id: str) -> list[LinkCard];

def:prot add_link(course_id: str, source_id: str, target_id: str, kind: Relation, why: str) -> bool;
