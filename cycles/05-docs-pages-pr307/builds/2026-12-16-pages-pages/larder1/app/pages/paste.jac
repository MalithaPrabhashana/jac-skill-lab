"""The paste page: AI reads a pasted recipe into a draft, which the cook reviews and corrects before it is saved."""

import from "@jac/runtime" { Link, RemoteError, navigate }

obj Row {
    has name: str,
        qty: str,
        unit: str,
        pick: str,
        price: str,
        allergens: list[str];

    def copied -> Row;
}

def:pub page -> JsxPage;
