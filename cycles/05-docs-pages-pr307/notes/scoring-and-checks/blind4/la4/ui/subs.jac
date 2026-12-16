"""The recipe page's AI panel: pick an allergen it contains and ask for substitutes for what brings it in."""

import from "@jac/runtime" { RemoteError }

def:pub SubstitutePanel(recipe_id: str, allergens: list[str]) -> JsxElement;
