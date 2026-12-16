"""Small parts every page shares: a loading line, a problem box with a retry button, allergen chips and money."""

def money(x: float) -> str;

def unit_price(x: float) -> str;

def Loading(text: str = "Loading…") -> JsxElement;

def Problem(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement | None;

def Chips(items: list[str], tone: str = "allergen") -> JsxElement;
