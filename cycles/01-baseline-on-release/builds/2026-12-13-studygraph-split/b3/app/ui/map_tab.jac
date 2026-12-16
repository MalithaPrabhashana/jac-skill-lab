import math;
import asyncio;
import from "@jac/runtime" { RemoteError, Link }

def node_radius(difficulty: str) -> float;

def kind_label(kind: str, outgoing: bool) -> str;

def kind_name(kind: str) -> str;

def layout_positions(
    ids: list[str], pairs: list[list[str]], width: float, height: float
) -> dict[str, list[float]];

def fit_view(pos: dict[str, list[float]], width: float, height: float) -> list[float];

def MapTab(course_id: str) -> JsxElement;

def ConceptPanel(
    detail: ConceptDetail,
    pick: Callable[[str], Coroutine[any, any, None]],
    unlink: Callable[[LinkedConcept], Coroutine[any, any, None]],
) -> JsxElement;
