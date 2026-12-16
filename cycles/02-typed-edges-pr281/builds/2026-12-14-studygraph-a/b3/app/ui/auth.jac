"""The sign-up and log-in screen a visitor sees before StudyGraph shows their courses."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with, signed_in_as }

def:pub AuthScreen(onSignedIn: Callable[[str], None]) -> JsxElement;
