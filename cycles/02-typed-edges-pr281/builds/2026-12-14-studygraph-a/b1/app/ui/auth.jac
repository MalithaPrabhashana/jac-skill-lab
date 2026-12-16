"""The sign-up and log-in screen a student sees before StudyGraph shows any of their data."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub AuthScreen(onDone: any) -> JsxElement;
