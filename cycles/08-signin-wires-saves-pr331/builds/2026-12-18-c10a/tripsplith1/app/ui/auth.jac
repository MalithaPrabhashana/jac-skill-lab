"""The form a person signs in or creates an account with, shown until someone is signed in."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def:pub AuthForm(onDone: any) -> JsxElement;
