"""One recipe: what it uses, its cost per serving, its allergens and where they come from, and who uses it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def AllergenList(sources: list[AllergenSource]) -> JsxElement;

def UsedInList(users: list[UsedInView]) -> JsxElement;

def:pub page(id: str) -> JsxPage;
