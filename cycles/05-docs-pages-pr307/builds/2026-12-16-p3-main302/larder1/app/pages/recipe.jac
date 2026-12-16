"""One recipe: what it uses, its cost per serving, its allergens and their sources, what uses it, and its steps."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def:pub page(id: str) -> JsxPage;
