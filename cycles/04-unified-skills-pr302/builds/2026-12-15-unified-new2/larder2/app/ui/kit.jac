"""Small pieces every page uses: money, a spinner, an error with a retry button, allergen chips."""

def money(amount: float) -> str;

def unit_price(price: float) -> str;

def amount(q: float) -> str;

def Spinner(label: str = "Loading…") -> JsxElement;

def Problem(text: str, retry: any = None, label: str = "Try again") -> JsxElement | None;

def Chips(items: list[str], empty: str = "") -> JsxElement;
