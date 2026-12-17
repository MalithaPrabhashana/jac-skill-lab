"""The sign-up page: a name, an email and a password make an account, and its profile."""

import from "@jac/runtime" { Link, RemoteError, navigate, sign_in_asks, sign_in_with, signed_in }

def handle_for(email: str) -> str;

def:pub page -> JsxPage;
