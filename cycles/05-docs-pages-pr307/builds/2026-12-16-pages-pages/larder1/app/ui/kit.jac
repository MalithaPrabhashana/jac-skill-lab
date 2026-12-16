"""Small pieces every page uses: money and quantity text, a spinner, and a notice with a retry button."""

def money(x: float) -> str;

def unit_price(x: float) -> str;

def amount(x: float) -> str;

def Spinner(label: str) -> JsxElement;

def Notice(text: str, kind: str = "error", onRetry: any = None) -> JsxElement | None;

def AllergenTags(items: list[str]) -> JsxElement;
