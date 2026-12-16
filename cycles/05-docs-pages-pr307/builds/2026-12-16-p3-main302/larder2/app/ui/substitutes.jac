"""A recipe page's substitutes panel: pick an allergen, and the AI suggests what could replace what brings it in."""

import from "@jac/runtime" { RemoteError }

def Substitutes(recipeId: str, allergens: list[str]) -> JsxElement;
