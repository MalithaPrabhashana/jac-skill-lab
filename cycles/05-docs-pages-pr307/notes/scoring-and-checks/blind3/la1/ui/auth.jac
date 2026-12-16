"""The sign-in screen: log in to an account, or make one, with a username and a password."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with, signed_in_as }

def AuthScreen(onDone: Callable[[str], None]) -> JsxElement;
