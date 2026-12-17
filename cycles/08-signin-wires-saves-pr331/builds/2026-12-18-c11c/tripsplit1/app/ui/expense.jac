"""The form that adds or edits an expense: what it was for, the amount, who paid, and how it is shared."""

import from "@jac/runtime" { RemoteError }

def:pub ExpenseForm(
    view: TripView,
    editing: ExpenseView | None,
    onSaved: Callable[[TripView], None],
    onCancel: Callable[[], None],
) -> JsxElement;
