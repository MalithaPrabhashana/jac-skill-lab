"""The larder page: every ingredient the cook keeps, with its unit, price and allergens, to add, change and remove."""

import from "@jac/runtime" { RemoteError }

def AllergenPicker(picked: list[str], onPick: any) -> JsxElement;

def IngredientForm(start: IngredientView | None, onSave: any, onCancel: any = None) -> JsxElement;

def:pub page -> JsxPage;
