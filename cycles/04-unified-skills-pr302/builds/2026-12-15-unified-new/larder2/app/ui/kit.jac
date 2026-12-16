"""The parts every page shares: a spinner, an error with a retry button, a notice, and allergen chips."""

def:pub Spinner(label: str = "Loading…") -> JsxElement;

def:pub ErrorNote(message: str, onRetry: any = None, label: str = "Try again") -> JsxElement;

def:pub Notice(message: str, ok: bool = True) -> JsxElement | None;

def:pub AllergenChips(items: list[str], empty: str = "none") -> JsxElement;
