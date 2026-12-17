"""A trip's page: its balances, settle-up list, payments, expenses newest first, and the form for one expense."""

import from "@jac/runtime" { Link, RemoteError, navigate, signed_in }

def:pub page(id: str) -> JsxPage;
