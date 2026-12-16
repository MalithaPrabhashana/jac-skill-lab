import time;
import from stdjac { RemoteRejected, ByError, commit, remove }

def keep_concept(c: Course, n: Note, found: FoundConcept) -> Concept | None;

def brief(k: Concept) -> Brief;

def concepts_in(n: Note) -> list[Concept];

def link_note(c: Course, n: Note);

def drop_note(c: Course, n: Note);

def prune_ideas(c: Course);

def concept_view(k: Concept) -> ConceptView;

def graph_view(c: Course) -> GraphView;

def:prot course_graph(course: str) -> GraphView;

def:prot suggest_missing(course: str) -> GraphView;

def:prot settle_idea(course: str, idea: str, keep: bool) -> GraphView;

def mastery_of(found: list[Concept]) -> float;
