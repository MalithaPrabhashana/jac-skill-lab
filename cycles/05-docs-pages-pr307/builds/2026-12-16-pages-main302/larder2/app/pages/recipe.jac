"""A recipe's page: what it uses, its cost per serving, every allergen however deep and where it comes from, and its users."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def UseRow(u: UseView, onQty: any, onRemove: any) -> JsxElement;

def AllergenList(items: list[AllergenView]) -> JsxElement;

def SubstitutesPanel(recipeId: str, allergens: list[str]) -> JsxElement;

def:pub page(id: str) -> JsxPage;
