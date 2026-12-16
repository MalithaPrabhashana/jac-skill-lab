"""Small parts every page draws with: money, a spinner, an error with a retry button, and allergen chips."""

def money(x: float) -> str;

def trim_number(x: float) -> str;

def unit_price(price: float, unit: str) -> str;

def amount(qty: float, unit: str) -> str;

def Spinner(label: str) -> JsxElement;

def ErrorNote(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement | None;

def AllergenChips(items: list[str], empty: str = "") -> JsxElement;

def EmptyState(title: str, children: any = None) -> JsxElement;
