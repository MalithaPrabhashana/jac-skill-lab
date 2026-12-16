"""A recipe: what it uses, its cost, every allergen it holds and where from, what uses it, and its steps."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def fmt_money(x: float) -> str;

def fmt_qty(x: float) -> str;

def unit_label(qty: float, unit: str) -> str;

def:pub page(id: str) -> JsxPage;
