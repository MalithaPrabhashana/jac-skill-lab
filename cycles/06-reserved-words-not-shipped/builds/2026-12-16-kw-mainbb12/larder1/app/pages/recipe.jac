"""One recipe: what it uses, its cost per serving, every allergen however deep and where it comes from, and what uses it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def UseRow(u: UseView, onRemove: Callable[[UseView], Coroutine[any, any, None]]) -> JsxElement;

def AllergenBlock(info: AllergenInfo) -> JsxElement;

def:pub page(id: str) -> JsxPage;
