"""Small shared pieces of the pages: a loading line, an error with a retry button, allergen tags and money."""

def:pub money(amount: float) -> str;

def:pub Loading(text: str = "Loading…") -> JsxElement;

def:pub ErrorNote(
    text: str, on_retry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement;

def:pub AllergenTags(allergens: list[str]) -> JsxElement;
