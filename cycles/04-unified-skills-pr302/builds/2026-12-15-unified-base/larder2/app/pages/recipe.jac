"""One recipe: what it uses, its cost per serving, every allergen at any depth and where it comes from, and its users."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def UseRow(use: UseInfo, onSave: any, onRemove: any) -> JsxElement;

def:pub page(id: str) -> JsxPage;
