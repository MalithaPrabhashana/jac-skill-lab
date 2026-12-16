"""The import page: paste a recipe, let the AI read it into a draft, review and correct the draft, then save it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

glob SAMPLE: str = "Pancakes (serves 4)\n\n"
    "200g plain flour\n"
    "2 eggs\n"
    "300ml milk\n"
    "1 tbsp butter, melted\n"
    "pinch of salt\n\n"
    "Whisk the flour, salt, eggs and milk into a smooth batter.\n"
    "Stir in the melted butter and rest for 10 minutes.\n"
    "Cook ladlefuls in a hot pan for a minute each side.";

def copy_item(
    it: DraftItem, name: str, qty: float, unit: str, price: float, allergens: list[str]
) -> DraftItem;

def:pub page -> JsxPage;
