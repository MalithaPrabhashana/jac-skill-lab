"""The Concept Map tab: the concepts as an interactive graph colored by mastery, with details and suggested links."""

import from "cytoscape" { default as cytoscape }

glob KIND_LABEL: dict[str, str] = {
    "prerequisite_of": "prerequisite of",
    "part_of": "part of",
    "related_to": "related to",
};

def kind_label(kind: str) -> str;

def level_label(level: str) -> str;

def tone_of(c: ConceptView) -> str;

def due_label(due: float, reviews: int) -> str;

def css_var(name: str) -> str;

def graph_style -> list[dict[str, any]];

def elements_of(m: MapView) -> list[dict[str, any]];

def:pub MapTab(course_id: str, onChanged: Callable[[], any]) -> JsxElement;

def ConceptPanel(detail: ConceptDetail, onPick: Callable[[str], any]) -> JsxElement;
