"""The sign-in and sign-up screen shown to anyone who is not signed in."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def AuthScreen(on_done: any, theme: str, on_theme: any) -> JsxElement;
