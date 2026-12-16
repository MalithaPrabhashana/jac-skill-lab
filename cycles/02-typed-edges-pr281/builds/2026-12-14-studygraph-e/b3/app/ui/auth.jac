"""The sign-in screen: logging in to an account, or making one, with the app's own username and password accounts."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def AuthScreen(onDone: any) -> JsxElement;
