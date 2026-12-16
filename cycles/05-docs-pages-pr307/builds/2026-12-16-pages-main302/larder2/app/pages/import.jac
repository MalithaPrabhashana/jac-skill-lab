"""Pasting a recipe: AI reads it into ingredients, quantities and steps, and the cook reviews the draft before it is saved."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def DraftRow(
    item: DraftItem, larder: list[IngredientView], onChange: any, onRemove: any
) -> JsxElement;

def:pub page -> JsxPage;
