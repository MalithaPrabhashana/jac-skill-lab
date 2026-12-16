"""Pieces every page shares: a loading line, an error with a retry button, an empty note, and money and amounts."""

def:pub money(amount: float) -> str;

def:pub unit_price(price: float) -> str;

def:pub amount(qty: float) -> str;

def:pub measure(qty: float, unit: str) -> str;

def:pub Loading(label: str = "Loading…") -> JsxElement;

def:pub Problem(message: str, retry: any = None, label: str = "Try again") -> JsxElement;

def:pub Empty(children: any) -> JsxElement;
