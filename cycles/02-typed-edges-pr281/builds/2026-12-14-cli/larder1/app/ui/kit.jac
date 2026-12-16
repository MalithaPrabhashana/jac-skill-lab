"""Small parts every page shows: a spinner, an error with a retry, allergen chips, money and quantities."""

glob ALLERGEN_LIST: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

def money(amount: float) -> str;

def amount(qty: float) -> str;

def Spinner(label: str = "Loading…") -> JsxElement;

def ErrorBox(message: str, onRetry: any = None, retryLabel: str = "Try again") -> JsxElement;

def AllergenChips(allergens: list[str], empty: str = "") -> JsxElement;

def AllergenPicker(picked: list[str], onPick: any) -> JsxElement;
