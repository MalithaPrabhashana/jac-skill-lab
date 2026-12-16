"""Small pieces every page shows: a loading line, an error with a retry button, allergen chips, money and amounts."""

def:pub Loading(label: str = "Loading…") -> JsxElement;

def:pub ErrorNote(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement | None;

def:pub AllergenChips(items: list[str], none_label: str = "") -> JsxElement;

def:pub money(amount: float) -> str;

def:pub unit_price(amount: float) -> str;

def:pub amount(qty: float, unit: str) -> str;
