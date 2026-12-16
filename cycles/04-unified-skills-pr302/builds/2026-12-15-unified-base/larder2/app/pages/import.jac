"""Import a recipe with AI: paste text, let AI read it into a draft, review and correct it, then save it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

glob SAMPLE: str = "Pizza dough (makes 2 bases)\n"
    "500g strong white flour\n"
    "7g dried yeast\n"
    "1 tsp salt\n"
    "2 tbsp olive oil\n"
    "325ml warm water\n"
    "Mix everything into a soft dough. Knead for 10 minutes, then leave to rise for an hour until "
    "doubled. Knock back and shape into two bases.";

def edited(
    it: DraftItem, name: str, quantity: float, unit: str, price: float, allergens: list[str]
) -> DraftItem;

def ItemRow(item: DraftItem, onChange: any, onRemove: any) -> JsxElement;

def:pub page -> JsxPage;
