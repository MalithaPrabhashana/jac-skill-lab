obj KnownConcept {
    has name: str,
        definition: str;
}

obj FoundConcept {
    has name: str,
        definition: str,
        difficulty: Difficulty,
        quote: str,
        same_as: str;
}

sem FoundConcept.name = "The concept's usual short name, singular, in sentence case: Calvin cycle.";
sem FoundConcept.definition = "One or two plain sentences, using only what the notes say.";
sem FoundConcept.difficulty = "How hard the idea is for a student meeting it in this course.";
sem FoundConcept.quote = "The sentence or line of the notes that best explains it, copied exactly.";
sem FoundConcept.same_as = "The name of the known concept this is, written exactly as it is "
    "listed, when it is the same idea under any name, abbreviation or spelling. Otherwise empty.";

def extract_concepts(
    title: str, passage: str, known: list[KnownConcept]
) -> list[FoundConcept] by llm(max_tokens=12000);

sem extract_concepts = "Find the key concepts a student must learn from a passage of lecture "
    "notes. Take the ideas worth a quiz question: usually 5 to 15, fewer for a short passage. "
    "Leave out dates, names of lecturers, page furniture and passing examples. Never list one idea "
    "twice.";
sem extract_concepts.known = "Concepts already found in this course's notes.";

obj FoundLink {
    has source: str,
        kind: Relation,
        target: str,
        why: str;
}

sem FoundLink = "One link, read as a sentence: source, kind, target. Right: Glycolysis PART_OF "
    "Cellular respiration. Wrong: Cellular respiration PART_OF Glycolysis.";
sem FoundLink.source = "A concept's name, exactly as listed. For PART_OF this is the smaller "
    "thing, the part.";
sem FoundLink.target = "Another concept's name, exactly as listed. For PART_OF this is the bigger "
    "thing, the whole that holds the source.";
sem FoundLink.kind = "How the source relates to the target. Prefer the first two to RELATED_TO.";
sem FoundLink.why = "Why, in one short sentence a student would understand.";

def link_concepts(
    concepts: list[KnownConcept], focus: list[str], linked: list[str]
) -> list[FoundLink] by llm(max_tokens=12000);

sem link_concepts = "Link the concepts of a course into a map for studying. Give the links that "
    "matter for understanding, so that each focus concept has at least one where a real one "
    "exists. Never repeat a pair that is already linked, in either direction.";
sem link_concepts.focus = "The concepts to link, to each other or to any listed concept.";
sem link_concepts.linked = "The pairs linked already.";

def suggest_missing(concepts: list[KnownConcept], linked: list[str]) -> list[FoundLink] by llm(
    max_tokens=8000
);

sem suggest_missing = "Look over a student's concept map and suggest up to 8 useful links it is "
    "missing, the most useful first. Only links the definitions clearly support. Give an empty "
    "list when nothing important is missing. Never repeat a pair that is already linked, in either "
    "direction.";
sem suggest_missing.linked = "The pairs linked already.";
