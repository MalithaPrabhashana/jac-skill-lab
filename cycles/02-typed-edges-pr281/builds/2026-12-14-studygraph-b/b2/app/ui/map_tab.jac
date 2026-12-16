"""The Concept Map tab: every concept of the course as an interactive graph, its details, and suggested links."""

import math;
import asyncio;
import from "@jac/runtime" { RemoteError }

def:pub layout_graph(
    ids: list[str],
    pairs: list[list[str]],
    seed: dict[str, list[float]],
    width: float,
    height: float,
) -> dict[str, list[float]];

def:pub fit_view(pos: dict[str, list[float]], aspect: float) -> list[float];

def:pub link_phrase(kind: str, outgoing: bool) -> str;

def:pub kind_label(kind: str) -> str;

def:pub MapTab(courseId: str) -> JsxElement;
