"""Pieces several pages show: loading and error states, empty states, allergen chips and number formatting."""

def:pub Spinner(label: str = "Loading…") -> JsxElement;

def:pub ErrorNote(message: str, retry: Callable[[], Coroutine[any, any, None]]) -> JsxElement;

def:pub Notice(message: str, tone: str = "info") -> JsxElement;

def:pub Empty(title: str, hint: str) -> JsxElement;

def:pub Chips(names: list[str], none_text: str = "") -> JsxElement;

def:pub money(x: float) -> str;

def:pub unit_price(x: float) -> str;

def:pub qty_text(x: float) -> str;

def:pub parse_number(text: str) -> float;
