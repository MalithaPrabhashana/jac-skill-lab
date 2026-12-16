"""The parts of a recipe's page: what it uses, the allergens it holds and where each comes from, and what uses it."""

import from "@jac/runtime" { Link }

def:pub UsesTable(
    uses: list[UseLine], onRemove: Callable[[UseLine], Coroutine[any, any, None]]
) -> JsxElement;

def:pub source_text(s: AllergenSource) -> str;

def:pub AllergenPanel(allergens: list[AllergenInfo]) -> JsxElement;

def:pub UsedInPanel(users: list[UsedIn]) -> JsxElement;
