"""The sign-in screen: log in or make an account with a username and a password."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub AuthScreen(on_done: Callable[[], Coroutine[any, any, None]]) -> JsxElement;
