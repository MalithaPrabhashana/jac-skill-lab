"""The sign-up and log-in form shown to anyone not signed in, on the accounts plugin's register and login actions."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub AuthPanel(onDone: Callable[[], any]) -> JsxElement;
