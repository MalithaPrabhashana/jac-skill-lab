"""The sign-in and sign-up screen shown to a visitor who is not signed in."""

import from "@jac/runtime" { sign_in_asks, sign_in_with }

def AuthScreen(onDone: Callable[[], Coroutine[any, any, None]]) -> JsxElement;
