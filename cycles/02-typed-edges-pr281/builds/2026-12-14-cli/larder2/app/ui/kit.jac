"""Small parts every page uses: notices, a spinner, allergen chips, and an error box with a retry button."""

def:pub Loading(text: str = "Loading…") -> JsxElement;

def:pub Notice(text: str, kind: str = "info") -> JsxElement | None;

def:pub Retry(text: str, onRetry: any, busy: bool = False) -> JsxElement | None;

def:pub Chips(items: list[str], empty: str = "") -> JsxElement;

def:pub money(amount: float) -> str;

def:pub amount(x: float) -> str;

def:pub unit_price(p: float) -> str;
