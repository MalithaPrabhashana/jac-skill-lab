"""Small parts every page shows: a spinner, an error with a retry button, an empty state and a page heading."""

def:pub Spinner(label: str = "Loading…") -> JsxElement;

def:pub ErrorBox(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement | None;

def:pub Empty(children: any) -> JsxElement;

def:pub money(x: float) -> str;

def:pub qty(x: float) -> str;

def:pub unit_price(x: float) -> str;

def:pub amount_text(q: float, unit: str) -> str;
