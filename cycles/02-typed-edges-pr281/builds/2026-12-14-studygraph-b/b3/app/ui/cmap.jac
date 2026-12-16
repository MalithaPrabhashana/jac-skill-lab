"""The Concept Map tab: an interactive graph of a course's concepts, coloured by mastery, with details and AI link ideas."""

import asyncio;
import math;
import from "@jac/runtime" { RemoteError }

obj Drag {
    has mode: str,
        id: str = "",
        sx: float = 0.0,
        sy: float = 0.0,
        ox: float = 0.0,
        oy: float = 0.0,
        moved: bool = False;
}

def kind_text(kind: str, outgoing: bool) -> str;

def kind_short(kind: str) -> str;

def radius_of(c: ConceptInfo) -> float;

def layout(concepts: list[ConceptInfo], links: list[LinkInfo]) -> dict[str, list[float]];

def fit_view(pos: dict[str, list[float]]) -> list[float];

def edge_line(a: list[float], b: list[float], ra: float, rb: float) -> list[float];

def MapTab(courseId: str, onChanged: any) -> JsxElement;
