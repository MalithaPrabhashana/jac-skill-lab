"""A trip's page: each member's balance, the payments that settle up, the expenses newest first, and the members."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def standing(cents: int) -> str;

def:pub page(id: str) -> JsxPage;
