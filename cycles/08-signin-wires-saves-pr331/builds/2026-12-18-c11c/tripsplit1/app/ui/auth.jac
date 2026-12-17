"""The sign-in and sign-up form: an email and a password, kept as an account by the app's accounts plugin."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub AuthForm(onDone: Callable[[], Coroutine[any, any, None]]) -> JsxElement;
