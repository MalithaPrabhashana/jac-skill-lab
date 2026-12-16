"""The Concept Map tab: an interactive graph of a course's concepts coloured by mastery, their details, and AI link ideas."""

import math;
import from "@jac/runtime" { Link, RemoteError }

glob VIEW_W: float = 1000.0,
     VIEW_H: float = 650.0;

def:pub layout_graph(
    nodes: list[MapNode], links: list[MapLink], w: float, h: float
) -> dict[str, list[float]];

def:pub radius_of(nd: MapNode) -> float;

def:pub short_label(name: str) -> str;

def:pub ConceptMapTab(courseId: str) -> JsxElement;
