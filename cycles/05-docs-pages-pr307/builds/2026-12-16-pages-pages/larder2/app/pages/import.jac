"""Paste a recipe: AI reads it into a draft the cook reviews, matched to their larder, before it is saved."""

import from "@jac/runtime" { Link, RemoteError, navigate }

glob ALL_ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

def:pub page -> JsxPage;
