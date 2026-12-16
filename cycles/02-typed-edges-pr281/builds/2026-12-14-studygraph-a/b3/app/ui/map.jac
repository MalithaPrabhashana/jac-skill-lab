"""The Concept Map tab: a course's concepts as an interactive cmap coloured by mastery, with details and suggested links."""

import asyncio;
import math;
import from js { JsNull }
import from "@jac/runtime" { Link, RemoteError }

glob WIDTH: float = 1000.0,
     HEIGHT: float = 640.0;

def level_of(mastery: float, reviews: int) -> str;

def level_label(level: str) -> str;

def kind_out(kind: str) -> str;

def kind_in(kind: str) -> str;

def layout(
    ids: list[str], links: list[ConceptLink], width: float, height: float
) -> dict[str, list[float]];

def:pub ConceptMap(courseId: str) -> JsxElement;
