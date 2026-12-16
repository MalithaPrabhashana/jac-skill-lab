"""How numbers read on the pages: money, quantities in their units, and a unit's price per kilo, litre or piece."""

def:pub money(x: float) -> str;

def:pub amount(x: float) -> str;

def:pub quantity(x: float, unit: str) -> str;

def:pub price_label(price: float, unit: str) -> str;

def:pub bulk(unit: str) -> float;

def:pub bulk_label(unit: str) -> str;
