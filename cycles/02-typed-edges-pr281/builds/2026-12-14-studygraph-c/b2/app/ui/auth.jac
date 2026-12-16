"""The sign-in screen: log in or create an account with a username, an optional email and a password."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def AuthScreen(onDone: any) -> JsxElement;
