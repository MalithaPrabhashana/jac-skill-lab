"""Small pieces every page uses: loading and error notes, allergen tags and pickers, money and quantity text."""

glob ALLERGEN_CHOICES: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

def money(x: float) -> str;

def unit_price(x: float) -> str;

def qty(x: float) -> str;

def Loading(text: str = "Loading…") -> JsxElement;

def ErrorNote(message: str, onRetry: any = None) -> JsxElement | None;

def AllergenTags(allergens: list[str], none_text: str = "") -> JsxElement;

def AllergenPicker(chosen: list[str], onChange: any) -> JsxElement;
