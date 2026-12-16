"""A recipe's page: what it uses, its cost per serving, its allergens however deep and their sources, and where it is used."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub page(id: str) -> JsxPage;
