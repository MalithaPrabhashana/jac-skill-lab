"""The import page: paste a recipe, let AI read it into a draft, review and correct the draft, then save it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

obj EditLine {
    has key: int,
        name: str,
        qty: str,
        unit: str,
        kind: str,
        match_id: str,
        price: str,
        allergens: list[str];
}

def to_edit(line: DraftLine, key: int) -> EditLine;

def changed(
    line: EditLine,
    name: str | None = None,
    qty: str | None = None,
    unit: str | None = None,
    kind: str | None = None,
    match_id: str | None = None,
    price: str | None = None,
    allergens: list[str] | None = None,
) -> EditLine;

def:pub page -> JsxPage;
