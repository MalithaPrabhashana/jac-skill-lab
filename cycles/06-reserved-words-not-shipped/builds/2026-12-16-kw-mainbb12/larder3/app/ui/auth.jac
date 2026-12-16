"""The sign-up and log-in form shown to a visitor who isn't signed in."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with, signed_in_account }

def:pub AuthScreen(onDone: Callable[[str], None]) -> JsxElement;
