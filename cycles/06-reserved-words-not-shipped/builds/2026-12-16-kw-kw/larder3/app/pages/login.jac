"""Signing in and making an account: a username and a password, with the reason when either is refused."""

import from "@jac/runtime" { RemoteError, navigate, sign_in_asks, sign_in_with, signed_in_as }

def:pub page -> JsxPage;
