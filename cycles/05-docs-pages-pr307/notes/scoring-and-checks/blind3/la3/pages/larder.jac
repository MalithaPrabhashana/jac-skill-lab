"""The larder: every ingredient with its unit, price per unit and allergens, and the form that adds or edits one."""

import from "@jac/runtime" { RemoteError }

glob ALL_ALLERGENS: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

def:pub page -> JsxPage;
