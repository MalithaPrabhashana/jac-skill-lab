"""A recipe's page: what it uses, its cost per serving, every allergen at any depth and its source, and where it is used."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub page(id: str) -> JsxPage;
