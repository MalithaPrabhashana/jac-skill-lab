"""The larder page: every ingredient with its unit, price per unit and allergens, and a form to add or change one."""

import from "@jac/runtime" { RemoteError }

glob ALLERGEN_CHOICES: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"];

def:pub page -> JsxPage;
