"""Importing a recipe: paste it, let AI read it into a draft, review and correct the draft, then save it."""

import from "@jac/runtime" { Link, RemoteError, navigate }

def put_text(xs: list[str], n: int, value: str) -> list[str];

def put_list(xs: list[list[str]], n: int, value: list[str]) -> list[list[str]];

def bulk_of(price: float, unit: str) -> str;

def per_unit(text: str, unit: str) -> float;

def bulk_label(unit: str) -> str;

def kind_label(kind: str) -> str;

def:pub page -> JsxPage;
