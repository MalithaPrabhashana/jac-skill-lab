"""A recipe's page: what it uses, its cost per serving, every allergen and where it comes from, and what uses it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub page(id: str) -> JsxPage;
