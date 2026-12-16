"""The sign-in card: log in to an account, or sign up for a new one."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with, signed_in_as }

def AuthForm(onDone: Callable[[str], None]) -> JsxElement;
