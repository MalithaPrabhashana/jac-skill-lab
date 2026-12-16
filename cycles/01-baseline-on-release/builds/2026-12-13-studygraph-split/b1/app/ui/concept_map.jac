import asyncio;
import math;
import from "@jac/runtime" { Link, RemoteError }

def layout_positions(concepts: list[ConceptInfo], links: list[LinkInfo]) -> dict[str, list[float]];

def fit_box(pos: dict[str, list[float]], aspect: float) -> list[float];

def inverse_relation(relation: str) -> str;

def link_class(relation: str) -> str;

def short_name(name: str) -> str;

def:pub ConceptMapTab(course_id: str) -> JsxElement;
