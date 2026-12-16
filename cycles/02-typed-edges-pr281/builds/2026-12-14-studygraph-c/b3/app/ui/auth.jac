"""The sign-in screen: log in to an account, or sign up for a new one."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with, signed_in_as }

def AuthScreen(on_signed_in: Callable[[str], None]) -> JsxElement;
