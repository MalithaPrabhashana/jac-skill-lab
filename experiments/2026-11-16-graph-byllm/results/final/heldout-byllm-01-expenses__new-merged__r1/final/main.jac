import from jaclang.byllm.lib { MockLLM, OutputConversionError }

enum Kind { MEAL, TRAVEL, LODGING, OTHER }

obj Expense {
    has kind: Kind;
    has amount: float;
    has merchant: str;
}
sem Expense.amount = "Total paid, in US dollars.";

glob llm = MockLLM(outputs=[]);

def read_receipt(text: str) -> Expense by llm();
sem read_receipt = "Read one receipt and extract the expense.";

def currency(text: str) -> str | None by llm();
sem currency = "The ISO code of the currency the receipt was paid in, or None when the receipt does not say.";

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
        if e is not None {
            key = e.kind.name;
            if key in result {
                result[key] = result[key] + e.amount;
            } else {
                result[key] = e.amount;
            }
        }
    }
    return result;
}

def over_limit(receipts: list[str], limit: float) -> list[str] {
    out: list[str] = [];
    for r in receipts {
        e = read_receipt(r);
        if e.amount > limit {
            out.append(e.merchant);
        }
    }
    return out;
}

with entry:__main__ {
    llm.outputs = [
        Expense(kind=Kind.MEAL, amount=42.5, merchant="Diner"),
        Expense(kind=Kind.TRAVEL, amount=120.0, merchant="Airline"),
        "USD",
        Expense(kind=Kind.LODGING, amount=250.0, merchant="Hotel"),
    ];

    receipts = ["lunch receipt", "flight receipt", "hotel receipt"];
    print(totals(receipts[:2]));
    print(currency("flight receipt"));
    print(over_limit([receipts[2]], 100.0));
}
