import math;
import asyncio;
import from "@jac/runtime" { Link, RemoteError }

glob BAND_NAMES: dict[str, str] = {"WEAK": "Weak", "LEARNING": "Learning", "STRONG": "Strong"},
     LEVELS: dict[str, str] = {"EASY": "Easy", "MEDIUM": "Medium", "HARD": "Hard"};

obj Held {
    has id: str,
        x: float,
        y: float;
}

obj Frame {
    has x: float,
        y: float,
        w: float,
        h: float;
}

def MapTab(course: str) -> JsxElement;

def relation_text(r: Relation, forward: bool) -> str;

def ConceptPanel(
    concept: ConceptView,
    web: GraphView,
    on_choose: Callable[[str], None],
    on_close: Callable[[], None],
    on_note: Callable[[str], None],
) -> JsxElement;

def whole(spots: list[Spot]) -> Frame;

def zoomed(f: Frame, ratio: float, px: float, py: float) -> Frame;

def lines_of(name: str) -> list[str];

def MapView(web: GraphView, chosen: str, on_choose: Callable[[str], None]) -> JsxElement;

def size_of(degree: int) -> float;

def MapLine(link: LinkView, a: Spot, b: Spot, ra: float, rb: float, look: str) -> JsxElement;
