"""A recipe page's substitutes panel: pick an allergen and ask AI what to use instead of what brings it in."""

import from "@jac/runtime" { RemoteError }

def Substitutes(recipeId: str, present: list[str]) -> JsxElement;
