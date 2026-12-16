"""The substitutes panel of a recipe: pick an allergen, ask the AI, and read each suggestion with its reason."""

import from "@jac/runtime" { RemoteError }

def SubstitutePanel(recipe_id: str, allergens: list[str]) -> JsxElement;
