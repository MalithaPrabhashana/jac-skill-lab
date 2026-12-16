"""Small pieces every page draws with: a spinner, an error with its retry, allergen tags, money and quantities."""

def money(x: float) -> str;

def qty_text(x: float) -> str;

def Spinner(label: str = "Loading…") -> JsxElement;

def ErrorBox(message: str, onRetry: any = None) -> JsxElement | None;

def AllergenTags(items: list[str], none_text: str = "") -> JsxElement;

def AllergenPicker(chosen: list[str], onChange: any) -> JsxElement;

def unit_price(x: float) -> str;

def plural(n: int, word: str) -> str;
