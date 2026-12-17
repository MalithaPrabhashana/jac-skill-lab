"""One trip: its members, balances, settle-up list, payments, and expenses.

The expenses are newest first, and forms add or edit an expense and record a payment."""

import from "@jac/runtime" { Link, navigate, RemoteError }

def:pub page(id: str) -> JsxPage;
