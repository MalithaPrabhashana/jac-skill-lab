"""The import page: paste a recipe, have AI read it, review what it found, and save it as a recipe."""

import from "@jac/runtime" { Link, RemoteError, navigate }

obj Row {
    has key: int,
        original: str,
        name: str,
        choice: str,
        qty: str,
        unit: str,
        price: str,
        allergens: list[str];
}

def row_of(n: int, d: DraftItem) -> Row;

def changed(r: Row, field: str, value: str) -> Row;

def with_allergen(r: Row, a: str) -> Row;

def:pub page -> JsxPage;
