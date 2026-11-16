import from jaclang.byllm.lib { MockLLM }
import from jaclang.byllm.exceptions { OutputConversionError }

glob llm = MockLLM(outputs=[
    "{\"kind\": 1, \"amount\": 42.5, \"merchant\": \"Cafe Luna\"}",
    "{\"kind\": 2, \"amount\": 120.0, \"merchant\": \"City Cabs\"}",
    "not a receipt",
    "not a receipt",
    "not a receipt",
    "not a receipt",
    "USD",
    "{\"kind\": 1, \"amount\": 42.5, \"merchant\": \"Cafe Luna\"}",
    "{\"kind\": 2, \"amount\": 120.0, \"merchant\": \"City Cabs\"}",
]);

enum Kind {
    MEAL,
    TRAVEL,
    LODGING,
    OTHER
}

obj Expense {
    has kind: Kind;
    has amount: float;
    has merchant: str;
}

sem Expense.amount = "Total paid, in US dollars.";

"""Read one receipt and extract the expense."""
def read_receipt(text: str) -> Expense by llm();

"""The ISO code of the currency the receipt was paid in, or None when the receipt does not say."""
def currency(text: str) -> str | None by llm();

def try_read(text: str) -> Expense | None {
    try {
        return read_receipt(text);
    } except OutputConversionError {
        return None;
    }
}

def totals(receipts: list[str]) -> dict[str, float] {
    result: dict[str, float] = {};
    for r in receipts {
        exp = try_read(r);
        if exp is None {
            continue;
        }
        key = exp.kind.name;
        result[key] = result.get(key, 0.0) + exp.amount;
    }
    return result;
}

def over_limit(receipts: list[str], limit: float) -> list[str] {
    merchants: list[str] = [];
    for r in receipts {
        exp = read_receipt(r);
        if exp.amount > limit {
            merchants.append(exp.merchant);
        }
    }
    return merchants;
}

with entry {
    receipts = [
        "Cafe Luna - lunch - $42.50",
        "City Cabs - airport ride - $120.00",
        "a smudged, unreadable scrap of paper",
    ];
    print(totals(receipts));
    print(currency(receipts[0]));
    print(over_limit(receipts[:2], 50.0));
}
