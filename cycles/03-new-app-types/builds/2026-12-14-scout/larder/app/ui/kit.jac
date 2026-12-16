"""Small building blocks every page shares: a spinner, an error with a retry button, a notice and money."""

def money(amount: float) -> str;

def qty_text(amount: float) -> str;

def Spinner(label: str = "Loading…") -> JsxElement;

def ErrorBox(message: str, onRetry: any = None) -> JsxElement;

def Notice(message: str, good: bool = True) -> JsxElement | None;

def AllergenTags(names: list[str]) -> JsxElement;
