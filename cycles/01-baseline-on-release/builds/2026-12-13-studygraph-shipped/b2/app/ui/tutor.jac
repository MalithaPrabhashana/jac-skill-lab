import asyncio;
import from "@jac/runtime" { Link, RemoteError }

def TutorTab(course: str) -> JsxElement;

def TurnBlock(turn: TurnView, on_note: Callable[[str], None], on_retry: any) -> JsxElement;

def Rich(text: str, cites: list[CiteView], on_note: Callable[[str], None]) -> JsxElement;

obj Block {
    has bullets: bool,
        lines: list[str];
}

def blocks_of(text: str) -> list[Block];

obj Span {
    has text: str,
        bold: bool = False,
        cite: int = 0;
}

def spans_of(text: str) -> list[Span];

def Inline(text: str, cites: list[CiteView], on_note: Callable[[str], None]) -> JsxElement;
