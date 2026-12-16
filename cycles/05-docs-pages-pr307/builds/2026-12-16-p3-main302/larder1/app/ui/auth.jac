"""The sign-in card: log in to an account, or make one, with a username and a password."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub AuthCard(onSignedIn: Callable[[], Coroutine[any, any, None]]) -> JsxElement;
