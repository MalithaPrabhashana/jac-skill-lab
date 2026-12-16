import from stdjac { RemoteRejected, ByError, jobj }

def link_infos(c: Course) -> list[LinkInfo];
def:prot concept_map(course_id: str) -> ConceptMap;
def:prot suggest_missing_links(course_id: str) -> SuggestResult;
def:prot add_link(course_id: str, source_id: str, target_id: str, relation: str) -> LinkInfo | None;
def:prot delete_link(link_id: str) -> bool;
