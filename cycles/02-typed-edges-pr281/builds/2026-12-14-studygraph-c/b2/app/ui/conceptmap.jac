"""The Concept Map tab: a graph of a course's concepts coloured by mastery, their details, and AI link suggestions."""

import asyncio;
import math;
import from "@jac/runtime" { RemoteError }

glob MAP_W: float = 1000.0,
     MAP_H: float = 680.0;

def layout(
    ids: list[str], pairs: list[list[str]], width: float, height: float
) -> dict[str, list[float]];

def fit(pos: dict[str, list[float]], width: float, height: float) -> dict[str, list[float]];

def declutter(
    pos: dict[str, list[float]], widths: dict[str, float], width: float, height: float
) -> dict[str, list[float]];

def kind_class(kind: str) -> str;

def node_radius(difficulty: str) -> float;

def ConceptMapTab(courseId: str, onGo: any) -> JsxElement;
