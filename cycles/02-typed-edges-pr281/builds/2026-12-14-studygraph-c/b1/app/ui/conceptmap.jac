"""The Concept Map tab: an interactive graph of concepts, colored by mastery, with details and AI link suggestions."""

import math;
import from "@jac/runtime" { RemoteError }

def layout_graph(count: int, pairs: list[list[int]]) -> list[list[float]];
def relation_text(kind: str, outgoing: bool) -> str;
def short_label(name: str) -> str;
def no_points -> dict[str, list[float]];
def ConceptMap(course_id: str, on_changed: any) -> JsxElement;
