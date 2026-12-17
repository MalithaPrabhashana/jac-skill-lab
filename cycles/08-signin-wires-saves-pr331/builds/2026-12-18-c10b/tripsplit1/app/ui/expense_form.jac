"""The form that adds or edits an expense: what, amount, who paid, and who shares it, equally or by exact amounts."""

import from "@jac/runtime" { RemoteError }

def cents_or_none(text: str) -> int;

def shown_shares(members: list[MemberView], chosen: list[str], total: int) -> dict[str, str];

def assigned(chosen: list[str], exact: dict[str, str]) -> int;

def exact_hint(total: int, given: int) -> str;

def:pub ExpenseForm(
    trip_id: str,
    members: list[MemberView],
    me_id: str,
    item: EntryView | None,
    done: Callable[[], None],
) -> JsxElement;
