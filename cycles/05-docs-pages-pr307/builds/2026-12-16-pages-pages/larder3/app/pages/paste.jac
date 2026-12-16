"""The import page: paste a recipe as text, let AI read it into a draft, review and correct the draft, then save it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

glob ALLERGEN_LIST: list[str] = ["gluten", "dairy", "egg", "nuts", "soy", "fish"],
     UNIT_LIST: list[str] = ["g", "ml", "piece"];

def:pub page -> JsxPage;
