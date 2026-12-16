"""Paste a recipe as text: AI reads it into a draft the cook reviews, matched to their larder, before it is saved."""

import from "@jac/runtime" { Link, RemoteError, navigate }

obj EditRow {
    has key: int,
        name: str,
        qty: str,
        unit: str,
        kind: str,
        match_id: str,
        price: str,
        allergens: list[str];
}

def DraftRow(row: EditRow, onRemove: Callable[[EditRow], None]) -> JsxElement;

def:pub page -> JsxPage;
