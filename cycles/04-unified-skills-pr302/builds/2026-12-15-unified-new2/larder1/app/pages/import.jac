"""The import page: a pasted recipe read by AI into a draft the cook reviews, matches and corrects before saving."""

import from "@jac/runtime" { Link, RemoteError, navigate }

obj Row {
    has name: str,
        qty: str,
        unit: str,
        match_id: str,
        price: str,
        allergens: list[str];
}

def:pub page -> JsxPage;
