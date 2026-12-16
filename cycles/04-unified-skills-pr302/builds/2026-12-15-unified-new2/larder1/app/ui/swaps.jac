"""The substitutes panel of a recipe page: pick an allergen and AI suggests what to use instead, each with its reason."""

import from "@jac/runtime" { RemoteError }

def Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement;
