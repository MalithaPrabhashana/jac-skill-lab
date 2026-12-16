"""The substitutes panel of a recipe's page: pick an allergen, ask AI, and read each suggestion with its reason."""

import from "@jac/runtime" { RemoteError }

def Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement;
