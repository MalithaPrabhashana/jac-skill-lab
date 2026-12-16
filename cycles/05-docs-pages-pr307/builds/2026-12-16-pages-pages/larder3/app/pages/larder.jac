"""The ingredients page: add, change and remove what is in the larder, each with its unit, price and allergens."""

import from "@jac/runtime" { RemoteError }

glob ALLERGEN_CHOICES: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     UNIT_CHOICES: list[str] = ["g", "ml", "piece"];

def:pub page -> JsxPage;
