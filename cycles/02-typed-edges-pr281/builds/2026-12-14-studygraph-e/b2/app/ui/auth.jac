"""The sign-up and log-in screen shown to anyone who is not signed in."""

import from "@jac/runtime" { sign_in_asks, sign_in_with }

def:pub AuthScreen(onSignedIn: Callable[[], any]) -> JsxElement;
