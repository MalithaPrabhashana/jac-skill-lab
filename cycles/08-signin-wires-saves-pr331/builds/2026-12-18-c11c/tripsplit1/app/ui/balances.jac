"""A trip's balances: what each member paid and owes, the fewest payments that settle up, and the payments made."""

import from "@jac/runtime" { RemoteError }

def signed_text(cents: int) -> str;

def:pub Balances(view: TripView, onChanged: Callable[[TripView], None]) -> JsxElement;
