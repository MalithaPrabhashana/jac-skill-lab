"""The Concept Map tab: an interactive graph of concepts colored by mastery, with details and AI link suggestions."""

import asyncio;
import math;

def layout(ids: list[str], pairs: list[list[int]], size: float) -> dict[str, list[float]];

def bounds(pos: dict[str, list[float]]) -> list[float];

def kind_label(kind: str, outgoing: bool) -> str;

def short(name: str) -> str;

def node_radius(c: ConceptView) -> float;

def ConceptMapTab(courseId: str, goTab: Callable[[str], None]) -> JsxElement;
