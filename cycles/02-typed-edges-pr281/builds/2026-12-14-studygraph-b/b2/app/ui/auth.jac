"""The welcome screen: signing in to an account, or creating one."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub AuthScreen(onDone: Callable[[], None]) -> JsxElement;
