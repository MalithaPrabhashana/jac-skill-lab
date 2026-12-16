"""The larder: every ingredient the cook keeps, with its unit, price per unit and allergens, to add, edit and remove."""

import from "@jac/runtime" { RemoteError }

def IngredientForm(start: IngredientInfo | None, onSave: any, onCancel: any = None) -> JsxElement;

def:pub page -> JsxPage;
