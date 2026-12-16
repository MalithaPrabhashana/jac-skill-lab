"""A recipe's page: what it uses, its cost per serving, every allergen however deep and where it comes from, and where it is used."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def AllergenWhere(allergen: str, sources: list[AllergenSource]) -> JsxElement;

def:pub page(id: str) -> JsxPage;
