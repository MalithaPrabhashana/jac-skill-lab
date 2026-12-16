"""A recipe's page: what it uses, its cost per serving, each allergen and where it comes from, and what uses it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def UseRow(
    u: UseView,
    onEdit: Callable[[UseView], None],
    onRemove: Callable[[UseView], Coroutine[any, any, None]],
) -> JsxElement;

def AllergenBlock(t: AllergenTrace) -> JsxElement;

def:pub page(id: str) -> JsxPage;
