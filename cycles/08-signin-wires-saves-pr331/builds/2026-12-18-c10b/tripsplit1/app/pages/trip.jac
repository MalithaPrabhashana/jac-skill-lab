"""A trip's page: its invite code, members and balances, settle-up list, payments and expenses, newest first."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub page(id: str) -> JsxPage;
