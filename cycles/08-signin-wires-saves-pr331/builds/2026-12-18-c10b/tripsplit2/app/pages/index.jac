"""The home page: the signed-in person's trips, a trip to start, and an invite code to join one by."""

import from "@jac/runtime" { Link, RemoteError, navigate, signed_in }

glob currencies: list[str] = [
    "EUR",
    "USD",
    "GBP",
    "LKR",
    "INR",
    "JPY",
    "AUD",
    "CAD",
    "CHF",
    "NOK",
    "SEK",
    "THB",
];

def:pub page -> JsxPage;
