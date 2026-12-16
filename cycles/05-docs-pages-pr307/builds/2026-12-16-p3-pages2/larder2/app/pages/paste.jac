"""The paste page: AI reads a recipe pasted as text, and the cook reviews and corrects it before it is saved."""

import from "@jac/runtime" { RemoteError, navigate }

obj Row {
    has name: str,
        kind: str,
        qty: str,
        unit: str,
        match_id: str,
        price: str,
        allergens: list[str],
        note: str;
}

def copy_row(r: Row) -> Row;

def:pub page -> JsxPage;
