"""The Concept Map tab: a draggable, zoomable map of concepts coloured by mastery, with details and suggested links."""

import asyncio;
import math;
import from "@jac/runtime" { RemoteError }

def layout(
    concepts: list[ConceptInfo],
    links: list[LinkInfo],
    w: float,
    h: float,
    start: dict[str, list[float]],
) -> dict[str, list[float]];

def fit_view(pos: dict[str, list[float]], w: float, h: float) -> list[float];

def moved_to(pos: dict[str, list[float]], cid: str, x: float, y: float) -> dict[str, list[float]];

def edge_color(kind: str) -> str;

def degree_of(cid: str, links: list[LinkInfo]) -> int;

def MapTab(course: CourseInfo, on_changed: Callable[[], None]) -> JsxElement;
