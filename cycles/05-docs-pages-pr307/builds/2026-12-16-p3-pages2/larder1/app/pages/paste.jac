"""Pasting a recipe: the AI reads it into a draft, which the cook reviews and corrects before it is saved."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def changed(it: DraftItem, field: str, text: str) -> DraftItem;

def:pub page -> JsxPage;
