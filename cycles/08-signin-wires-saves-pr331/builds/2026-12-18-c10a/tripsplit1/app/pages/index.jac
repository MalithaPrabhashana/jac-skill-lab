"""The home page: the signed-in person's trips, a form to start one and a form to join one by its invite code."""

import from "@jac/runtime" { Link, RemoteError, navigate, sign_out, signed_in }

glob currencies: list[str] = [
    "EUR",
    "USD",
    "GBP",
    "CHF",
    "CAD",
    "AUD",
    "NZD",
    "SEK",
    "NOK",
    "DKK",
    "PLN",
    "CZK",
    "INR",
    "LKR",
    "SGD",
    "ZAR",
    "BRL",
    "MXN",
];

def:pub page -> JsxPage;
