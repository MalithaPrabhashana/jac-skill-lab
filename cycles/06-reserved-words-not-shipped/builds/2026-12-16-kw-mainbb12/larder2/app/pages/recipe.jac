"""A recipe's page: what it uses, its cost per serving, its allergens and their sources, where it is used, its steps."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def UsedInList(items: list[UsedInView]) -> JsxElement;

def AllergenList(infos: list[AllergenInfo]) -> JsxElement;

def:pub page(id: str) -> JsxPage;
