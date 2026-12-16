"""Small parts every page uses: a loading line, an error notice with a retry button, allergen chips and pickers."""

def money(amount: float) -> str;

def qty(amount: float) -> str;

def Loading(label: str = "Loading…") -> JsxElement;

def Notice(
    message: str, onRetry: Callable[[], any] | None = None, tone: str = "error"
) -> JsxElement | None;

def AllergenChips(items: list[str], empty: str = "") -> JsxElement;

def AllergenPicker(value: list[str], onChange: Callable[[list[str]], None]) -> JsxElement;
