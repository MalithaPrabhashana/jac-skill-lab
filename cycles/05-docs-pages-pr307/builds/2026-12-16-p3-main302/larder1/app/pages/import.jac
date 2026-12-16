"""Import: paste a recipe, let AI read it into ingredients, quantities and steps, review the draft, then save it."""

import from "@jac/runtime" { RemoteError, navigate }

glob EXAMPLE: str = "Pancakes (makes 8)\n\n"
    "200g plain flour\n"
    "2 eggs\n"
    "300ml milk\n"
    "1 tbsp sugar\n"
    "25g butter, melted\n"
    "pinch of salt\n\n"
    "Whisk the flour, sugar and salt. Beat in the eggs and milk to a smooth batter, then stir in "
    "the butter. Rest 10 minutes. Cook ladlefuls in a hot pan, 1 minute a side.";

def item_with(
    it: DraftItem,
    kind: str | None = None,
    name: str | None = None,
    quantity: float | None = None,
    unit: str | None = None,
    existing_id: str | None = None,
    price: float | None = None,
    allergens: list[str] | None = None,
) -> DraftItem;

def match_value(it: DraftItem) -> str;

def:pub page -> JsxPage;
