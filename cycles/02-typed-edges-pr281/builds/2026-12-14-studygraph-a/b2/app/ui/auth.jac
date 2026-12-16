"""The welcome screen: what StudyGraph does, and the form to log in or create an account."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def AuthForm(onDone: any) -> JsxElement;
