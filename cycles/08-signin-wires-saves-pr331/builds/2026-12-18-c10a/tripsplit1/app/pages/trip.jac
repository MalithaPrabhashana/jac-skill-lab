"""A trip's page: its members and balances, its expenses newest first, and its invite code."""

import from "@jac/runtime" { Link, RemoteError, navigate, signed_in }

def:pub page(id: str) -> JsxPage;
