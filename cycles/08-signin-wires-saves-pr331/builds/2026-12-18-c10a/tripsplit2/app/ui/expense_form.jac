"""The form that adds an expense to a trip or changes one: what it was for, the amount, who paid and who shares it."""

import from "@jac/runtime" { RemoteError }

def:pub ExpenseForm(
    trip: str,
    members: list[MemberLine],
    me: str,
    start: ExpenseLine | None,
    done: Callable[[TripView], None],
    cancel: Callable[[], None],
) -> JsxElement;
