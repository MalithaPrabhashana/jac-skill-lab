"""A recipe's page: what it uses, its cost per serving, every allergen however deep and its source, and what uses it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def UseLine(u: UseRow, onSave: any, onRemove: any) -> JsxElement;

def Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement;

def:pub page(id: str) -> JsxPage;
