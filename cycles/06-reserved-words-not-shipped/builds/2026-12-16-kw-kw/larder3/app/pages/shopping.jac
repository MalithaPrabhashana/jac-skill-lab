"""The shopping list: every ingredient the week's meals need, recipes inside them expanded, with the total cost."""

import from "@jac/runtime" { Link, RemoteError }

def money(x: float) -> str;

def amount(x: float, unit: str) -> str;

def:pub page -> JsxPage;
