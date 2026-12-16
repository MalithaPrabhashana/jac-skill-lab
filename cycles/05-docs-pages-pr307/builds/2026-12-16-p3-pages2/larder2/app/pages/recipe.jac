"""A recipe's page: what it uses, its cost per serving, every allergen it holds and from where, and what uses it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub page(id: str) -> JsxPage;
