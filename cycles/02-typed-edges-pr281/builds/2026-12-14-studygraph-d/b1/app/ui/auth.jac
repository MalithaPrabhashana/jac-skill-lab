"""The sign-in and sign-up screen, drawn by the app over the accounts plugin's register and login actions."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub AuthScreen(on_done: Callable[[], Coroutine[any, any, None]]) -> JsxElement;
