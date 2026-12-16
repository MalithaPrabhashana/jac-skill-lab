"""The Concept Map tab: every concept as a graph coloured by mastery, its details, and AI-suggested missing links."""

import math;
import from "@jac/runtime" { Link, RemoteError }
import from js { JsNull }

glob KIND_LABEL: dict[str, str] = {
    "prerequisite_of": "prerequisite of",
    "part_of": "part of",
    "related_to": "related to",
};

def kind_phrase(kind: str, outgoing: bool) -> str;

def force_layout(
    ids: list[str], pairs: list[list[int]], width: float, height: float
) -> dict[str, list[float]];

def degree_of(data: MapData) -> dict[str, int];

def neighbours_of(data: MapData, id: str) -> set[str];

def Detail(
    courseId: str,
    conceptId: str,
    detail: ConceptDetail | None,
    loading: bool,
    problem: str,
    onPick: any,
    onRetry: any,
) -> JsxElement;

def draw_map(
    data: MapData, pos: dict[str, list[float]], zoom: float, selected: str, query: str, onDown: any
) -> list[JsxElement];

def MapTab(courseId: str) -> JsxElement;
