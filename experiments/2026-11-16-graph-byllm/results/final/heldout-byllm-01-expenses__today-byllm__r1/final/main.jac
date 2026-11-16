import from jaclang.byllm.lib { MockLLM, OutputConversionError }

enum Kind { MEAL, TRAVEL, LODGING, OTHER }

obj Expense {
    has kind: Kind;
    has amount: float;
    has merchant: str;
}
sem Expense.kind = "The category of the expense.";
sem Expense.amount = "Total paid, in US dollars.";
sem Expense.merchant = "The name of the merchant on the receipt.";

glob llm = MockLLM(outputs=[
    Expense(kind=Kind.MEAL, amount=42.50, merchant="Cafe Luna"),
    Expense(kind=Kind.TRAVEL, amount=120.0, merchant="City Taxi"),
    Expense(kind=Kind.LODGING, amount=250.0, merchant="Grand Hotel"),
    Expense(kind=Kind.MEAL, amount=42.50, merchant="Cafe Luna"),
    Expense(kind=Kind.TRAVEL, amount=120.0, merchant="City Taxi"),
    Expense(kind=Kind.LODGING, amount=250.0, merchant="Grand Hotel"),
    "USD",
    None,
]);

def read_receipt(text: str) -> Expense by llm();
sem read_receipt = "Read one receipt and extract the expense.";
sem read_receipt.text = "The raw text of a single receipt.";

def currency(text: str) -> str | None by llm();
sem currency = "The ISO code of the currency the receipt was paid in, or None when the receipt does not say.";
sem currency.text = "The raw text of a single receipt.";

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
        expense = try_read(r);
        if expense is None {
            continue;
        }
        key = expense.kind.name;
        result[key] = result.get(key, 0.0) + expense.amount;
    }
    return result;
}

def over_limit(receipts: list[str], limit: float) -> list[str] {
    merchants: list[str] = [];
    for r in receipts {
        expense = read_receipt(r);
        if expense.amount > limit {
            merchants.append(expense.merchant);
        }
    }
    return merchants;
}

with entry:__main__ {
    receipts = [
        "Cafe Luna - lunch - $42.50",
        "City Taxi - airport ride - $120.00",
        "Grand Hotel - 1 night - $250.00",
    ];
    print(totals(receipts));
    print(over_limit(receipts, 50.0));
}
