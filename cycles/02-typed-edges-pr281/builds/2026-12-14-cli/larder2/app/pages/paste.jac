"""The paste page: AI reads a pasted recipe into a draft, which the cook reviews and corrects before it is saved."""

import from "@jac/runtime" { Link, RemoteError, navigate }

glob SAMPLE: str = "Pancakes (makes 8)\n\n"
    "200g plain flour\n"
    "2 eggs\n"
    "300ml milk\n"
    "1 tbsp butter, melted\n"
    "1 tsp sugar\n\n"
    "1. Whisk the flour, sugar, eggs and milk into a smooth batter.\n"
    "2. Stir in the melted butter.\n"
    "3. Fry ladlefuls in a hot pan until golden on both sides.";

def with_item(items: list[DraftItem], n: int, item: DraftItem) -> list[DraftItem];

def changed(it: DraftItem, field: str, value: any) -> DraftItem;

def:pub page -> JsxPage;
