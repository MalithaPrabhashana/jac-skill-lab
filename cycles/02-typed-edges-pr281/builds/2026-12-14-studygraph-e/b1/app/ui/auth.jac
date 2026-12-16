"""The sign-in and sign-up screen shown to a visitor who is not signed in."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with, signed_in_as }

def AuthScreen(onSignedIn: Callable[[str], None]) -> JsxElement;
