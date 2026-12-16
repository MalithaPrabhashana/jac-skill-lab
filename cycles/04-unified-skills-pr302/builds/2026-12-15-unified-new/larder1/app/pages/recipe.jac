"""A recipe's page: what it uses, its cost per serving, its allergens and where they come from, and where it is used."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def UseRow(
    line: UseLine, onSave: Callable[[UseLine, float], any], onRemove: Callable[[UseLine], any]
) -> JsxElement;

def SwapPanel(recipe_id: str, allergens: list[str]) -> JsxElement;

def:pub page(id: str) -> JsxPage;
