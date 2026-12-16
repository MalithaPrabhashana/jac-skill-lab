"""Small parts every page shares: loading and error notices, allergen chips, and how money and amounts are written."""

def money(x: float) -> str;

def amount(x: float) -> str;

def Loading(label: str = "Loading…") -> JsxElement;

def ErrorNote(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement | None;

def AllergenChips(items: list[str], none_label: str = "No allergens") -> JsxElement;
