"""Small parts every page shows: a spinner, an error with its retry button, allergen chips, and money as text."""

glob ALLERGEN_NAMES: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     UNIT_NAMES: list[str] = ["g", "ml", "piece"];

def:pub money(amount: float) -> str;

def:pub unit_price(amount: float) -> str;

def:pub qty_text(amount: float) -> str;

def:pub problem(e: any) -> str;

def:pub Spinner(label: str = "Loading…") -> JsxElement;

def:pub ErrorBox(message: str, onRetry: Callable[[], any] | None = None) -> JsxElement | None;

def:pub Chips(names: list[str], empty: str = "") -> JsxElement;
