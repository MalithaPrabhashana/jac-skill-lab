"""A trip's page: its members and invite code, its expenses, balances, the payments that settle it, and leaving it."""

import from "@jac/runtime" { Link, RemoteError, navigate, signed_in }

def cents_or(text: str) -> int;

def toggled(items: list[str], item: str, on: bool) -> list[str];

def ExpenseForm(
    view: TripView,
    editing: ExpenseView | None,
    on_saved: Callable[[TripView], None],
    on_cancel: Callable[[], None],
) -> JsxElement;

def ExpenseCard(
    e: ExpenseView,
    on_edit: Callable[[str], None],
    on_delete: Callable[[str], Coroutine[any, any, None]],
) -> JsxElement;

def:pub page(id: str) -> JsxPage;
