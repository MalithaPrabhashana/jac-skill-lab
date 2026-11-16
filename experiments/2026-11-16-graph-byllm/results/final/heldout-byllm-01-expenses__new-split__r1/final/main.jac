import from jaclang.byllm.lib { MockLLM, OutputConversionError }

glob llm = MockLLM(outputs=[]);

enum Kind { MEAL, TRAVEL, LODGING, OTHER }

obj Expense {
    has kind: Kind;
    has amount: float;
    has merchant: str;
}
sem Expense.amount = "Total paid, in US dollars.";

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
    for receipt in receipts {
        expense = try_read(receipt);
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
    for receipt in receipts {
        expense = read_receipt(receipt);
        if expense.amount > limit {
            merchants.append(expense.merchant);
        }
    }
    return merchants;
}

with entry:__main__ {
    llm.outputs = [
        Expense(kind=Kind.MEAL, amount=42.5, merchant="Cafe Luna"),
        Expense(kind=Kind.TRAVEL, amount=120.0, merchant="City Taxi"),
        "USD",
    ];

    print(read_receipt("Cafe Luna, lunch, total $42.50"));
    print(read_receipt("City Taxi, ride, total $120.00"));
    print(currency("Cafe Luna, lunch, total $42.50"));
}
