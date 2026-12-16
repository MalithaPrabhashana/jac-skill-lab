"""The Concept Map tab: a graph of a course's concepts colored by mastery, with details, search and suggested links."""

import math;
import from "@jac/runtime" { Link }

glob MAP_W: float = 1000.0,
     MAP_H: float = 640.0;

obj Drag {
    has mode: str = "",
        id: str = "",
        sx: float = 0.0,
        sy: float = 0.0,
        ox: float = 0.0,
        oy: float = 0.0,
        moved: bool = False;
}

def layout_graph(
    ids: list[str], links: list[LinkInfo], w: float, h: float
) -> dict[str, list[float]];

def kind_color(kind: str) -> str;

def ConceptMapTab(courseId: str) -> JsxElement;
