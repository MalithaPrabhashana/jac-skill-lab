"""A recipe's page: what it uses, its cost per serving, every allergen however deep and where from, and what uses it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def UseRow(use: UseView, onSave: any, onRemove: any) -> JsxElement;

def:pub page(id: str) -> JsxPage;
