"""Building a course's knowledge graph: splitting notes into parts, merging found concepts, and saving links."""

obj Merged {
    has added: int = 0,
        merged: int = 0,
        names: list[str] = [];
}

def concept_key(name: str) -> str;

def split_parts(text: str, size: int = 12000) -> list[str];

def known_names(c: Course) -> list[str];

def find_aliases(c: Course, found: list[FoundConcept]) -> dict[str, str];

def concepts_by_key(c: Course) -> dict[str, Concept];

def merge_found(c: Course, n: Note, found: list[FoundConcept], aliases: dict[str, str]) -> Merged;

def briefs(c: Course, focus: list[str], most: int = 150) -> list[Brief];

def link_pairs(c: Course) -> set[str];

def kind_word(kind: LinkKind) -> str;

def valid_links(c: Course, links: list[FoundLink]) -> list[LinkSuggestion];

def save_links(c: Course, links: list[FoundLink]) -> int;

def excerpt_for(k: Concept, most: int = 900) -> str;
