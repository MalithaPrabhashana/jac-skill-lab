"""The form that adds an expense to a trip or edits one: what, how much, who paid, and who shares it."""

import from "@jac/runtime" { RemoteError }

def:pub ExpenseForm(
    trip_id: str,
    members: list[MemberView],
    me: str,
    start: ExpenseView | None,
    onDone: Callable[[], Coroutine[any, any, None]],
    onCancel: Callable[[], None],
) -> JsxElement;
