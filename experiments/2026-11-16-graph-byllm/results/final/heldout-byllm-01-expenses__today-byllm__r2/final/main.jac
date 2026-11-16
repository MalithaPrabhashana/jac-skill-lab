import from jaclang.byllm.lib { MockLLM, OutputConversionError }

enum Kind { MEAL, TRAVEL, LODGING, OTHER }

obj Expense {
    has kind: Kind;
    has amount: float;
    has merchant: str;
}
sem Expense.amount = "Total paid, in US dollars.";

glob llm = MockLLM(outputs=[
    Expense(kind=Kind.MEAL, amount=42.5, merchant="Cafe Luna"),
    Expense(kind=Kind.TRAVEL, amount=20.0, merchant="City Bus"),
    Expense(kind=Kind.TRAVEL, amount=150.0, merchant="City Taxi"),
    Expense(kind=Kind.LODGING, amount=30.0, merchant="Budget Inn"),
    "USD",
]);

def read_receipt(text: str) -> Expense by llm();
sem read_receipt = "Read one receipt and extract the expense.";
sem read_receipt.text = "The full text of the receipt.";

def currency(text: str) -> str | None by llm();
sem currency = "The ISO code of the currency the receipt was paid in, or None when the receipt does not say.";
sem currency.text = "The full text of the receipt.";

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
        e = try_read(r);
        if e is None {
            continue;
        }
        key = e.kind.name;
        if key in result {
            result[key] += e.amount;
        } else {
            result[key] = e.amount;
        }
    }
    return result;
}

def over_limit(receipts: list[str], limit: float) -> list[str] {
    result: list[str] = [];
    for r in receipts {
        e = read_receipt(r);
        if e.amount > limit {
            result.append(e.merchant);
        }
    }
    return result;
}

with entry {
    print(totals(["receipt A (readable)", "receipt B (garbled)"]));
    print(over_limit(["receipt C (taxi $150)", "receipt D (inn $30)"], 100.0));
    print(currency("receipt A (readable)"));
}
