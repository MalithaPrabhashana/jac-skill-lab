"""A trip's page for its members: the invite code, the members and the expenses, newest first."""

import from "@jac/runtime" { Link, navigate, signed_in, RemoteError }

def expense_by_id(view: TripView, id: str) -> ExpenseView | None;

def shared_text(x: ExpenseView, names: dict[str, str], everyone: int) -> str;

def:pub page(id: str) -> JsxPage;
