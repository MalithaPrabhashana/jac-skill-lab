"""The substitutes panel of a recipe: pick an allergen, ask the AI, and see each suggestion with its reason."""

import from "@jac/runtime" { RemoteError }

def Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement;
