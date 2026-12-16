"""Small pieces every page uses: a loading line, an error with a retry button, and allergen chips."""

def Loading(text: str = "Loading…") -> JsxElement;

def Problem(message: str, onRetry: any = None) -> JsxElement | None;

def Allergens(names: list[str], empty: str = "") -> JsxElement;
