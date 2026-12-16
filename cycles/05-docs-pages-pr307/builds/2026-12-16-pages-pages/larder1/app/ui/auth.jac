"""The sign-in panel: log in to an account, or make one, with a username and a password."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def AuthPanel(onDone: Callable[[str], None]) -> JsxElement;
