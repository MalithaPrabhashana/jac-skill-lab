"""The substitutes panel of a recipe page: pick an allergen and ask AI how to cook without it."""

import from "@jac/runtime" { RemoteError }

def:pub SubstitutesPanel(recipe_id: str, allergens: list[str]) -> JsxElement;
