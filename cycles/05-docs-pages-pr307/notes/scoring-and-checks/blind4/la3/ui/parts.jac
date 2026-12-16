"""Small parts every page shares: a loading line, an error with a retry button, allergen chips and money."""

def Loading(label: str = "Loading…") -> JsxElement;

def ErrorNote(message: str, onRetry: any = None, retry_label: str = "Try again") -> JsxElement
    | None;

def AllergenChips(allergens: list[str], none_label: str = "") -> JsxElement | None;

def money(amount: float) -> str;

def quantity(amount: float) -> str;

def unit_price(amount: float) -> str;
