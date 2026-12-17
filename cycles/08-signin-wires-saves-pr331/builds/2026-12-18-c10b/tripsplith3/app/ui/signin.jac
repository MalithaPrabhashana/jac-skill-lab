"""The sign-in and sign-up form that stands in for every page until someone is signed in; done runs once they are."""

import from "@jac/runtime" { RemoteError, sign_in_asks, sign_in_with }

def handle_for(email: str) -> str;

def:pub SignIn(done: any) -> JsxElement;
