"""The Concept Map tab: an interactive graph of a course's concepts coloured by mastery, with details and link tools."""

import math;
import from "@jac/runtime" { Link, RemoteError }

glob W: float = 1000.0,
     H: float = 680.0;

glob KINDS: list[list[str]] = [
    ["prerequisite_of", "prerequisite of"],
    ["part_of", "part of"],
    ["related_to", "related to"],
];

def kind_label(kind: str) -> str;

def radius(difficulty: str) -> float;

def short(name: str) -> str;

def layout(count: int, pairs: list[list[int]]) -> list[list[float]];

def ConceptMapTab(course_id: str, onChanged: any) -> JsxElement;

def edge_end(a: list[float], b: list[float], r: float) -> list[float];

def ConceptPanel(
    detail: ConceptDetail | None,
    others: list[ConceptNode],
    link_target: str,
    link_kind: str,
    onPick: any,
    onClose: any,
    onUnlink: any,
    onTarget: any,
    onKind: any,
    onLink: any,
    course_id: str,
) -> JsxElement | None;
