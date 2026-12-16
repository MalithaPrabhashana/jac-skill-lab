"""The Concept Map tab: a course's concepts as an interactive graph coloured by mastery, with details and suggested links.

The layout is a small force simulation run in the page (`layout_graph`); the view pans,
zooms and lets nodes be dragged. A list view shows the same concepts for small screens."""

import math;
import from "@jac/runtime" { RemoteError }

glob KIND_LABEL: dict[str, str] = {
    "prerequisite_of": "is a prerequisite of",
    "part_of": "is part of",
    "related_to": "is related to",
};

def:pub layout_graph(ids: list[str], links: list[LinkInfo]) -> dict[str, list[float]];

def:pub ConceptMapTab(course_id: str) -> JsxElement;

def:pub ConceptPanel(
    course_id: str,
    concept_id: str,
    on_pick: Callable[[str], None],
    on_close: Callable[[], None],
    on_note: Callable[[str], None],
) -> JsxElement;
