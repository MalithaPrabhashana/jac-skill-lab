import from stdjac { ByError }

def:prot course_map(course_id: str) -> CourseMap;

def:prot weak_foundations(course_id: str, concept_id: str) -> list[ConceptCard];

def:prot suggest_links(course_id: str) -> SuggestionReply;

def:prot add_link(course_id: str, source: str, target: str, kind: LinkKind) -> bool;
