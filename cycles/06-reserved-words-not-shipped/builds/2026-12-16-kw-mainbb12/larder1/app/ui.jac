"""Parts every page shares: money, a spinner, an error note with a retry button, and the sign-in form."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with, signed_in_as }

def money(x: float) -> str;

def unit_money(x: float) -> str;

def qty_text(x: float) -> str;

def Spinner(label: str = "Loading") -> JsxElement;

def ErrorNote(
    message: str, onRetry: Callable[[], Coroutine[any, any, None]] | None = None
) -> JsxElement;

def LoginForm(onDone: Callable[[str], None]) -> JsxElement;
