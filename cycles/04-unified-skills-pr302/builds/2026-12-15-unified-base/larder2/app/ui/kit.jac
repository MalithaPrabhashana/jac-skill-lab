"""Small parts every page draws with: a spinner, an error with a retry button, allergen chips and money."""

def:pub money(amount: float) -> str;

def:pub qty(amount: float) -> str;

def:pub unit_price(amount: float) -> str;

def:pub problem(err: any) -> str;

def:pub Loading(text: str = "Loading…") -> JsxElement;

def:pub ErrorBox(message: str, onRetry: any = None, retry: str = "Retry") -> JsxElement;

def:pub AllergenChips(allergens: list[str], none: str = "No allergens") -> JsxElement;

def:pub AllergenPicker(chosen: list[str], options: list[str], onChange: any) -> JsxElement;
