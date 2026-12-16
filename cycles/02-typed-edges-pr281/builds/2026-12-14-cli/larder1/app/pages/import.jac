"""Paste a recipe as plain text, let AI read it into a draft, review and correct the draft, then save it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def copy_item(
    it: DraftItem,
    name: str | None = None,
    quantity: float | None = None,
    unit: str | None = None,
    kind: str | None = None,
    target_id: str | None = None,
    price: float | None = None,
    allergens: list[str] | None = None,
) -> DraftItem;

def:pub page -> JsxPage;
