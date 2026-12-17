"""A signed-in person's home: their trips, and forms to start a trip or join one by its invite code."""

import from "@jac/runtime" { Link, navigate, RemoteError }

glob CURRENCIES: list[str] = [
    "EUR",
    "USD",
    "GBP",
    "JPY",
    "AUD",
    "CAD",
    "CHF",
    "INR",
    "LKR",
    "SEK",
    "NOK",
    "DKK",
    "NZD",
    "SGD",
    "THB",
    "MXN",
    "BRL",
    "ZAR",
];

def StandingPill(cents: int) -> JsxElement;

def:pub Home(who: Me, onSignOut: Callable[[], Coroutine[any, any, None]]) -> JsxElement;
