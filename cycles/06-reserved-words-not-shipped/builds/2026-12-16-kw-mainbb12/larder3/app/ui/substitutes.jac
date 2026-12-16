"""The recipe page's AI panel: pick an allergen and get a substitute, with a reason, for what brings it in."""

import from "@jac/runtime" { RemoteError }

def:pub Substitutes(recipe_id: str, allergens: list[str]) -> JsxElement;
