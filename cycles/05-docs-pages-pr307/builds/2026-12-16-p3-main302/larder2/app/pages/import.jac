"""The import page: paste a recipe, let the AI read it into a draft, review and correct the draft, then save it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def remake(
    x: DraftItem, name: str, link: str, qty: str, unit: str, price: str, allergens: list[str]
) -> DraftItem;

def:pub page -> JsxPage;
