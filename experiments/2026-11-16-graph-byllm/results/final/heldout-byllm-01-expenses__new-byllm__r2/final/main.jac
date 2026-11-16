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
    for r in receipts {
        expense = try_read(r);
        if expense is None {
            continue;
        }
        key = expense.kind.name;
        if key in result {
            result[key] = result[key] + expense.amount;
        } else {
            result[key] = expense.amount;
        }
    }
    return result;
}

def over_limit(receipts: list[str], limit: float) -> list[str] {
    result: list[str] = [];
    for r in receipts {
        expense = read_receipt(r);
        if expense.amount > limit {
            result.append(expense.merchant);
        }
    }
    return result;
}

with entry:__main__ {
    llm.outputs = [
        Expense(kind=Kind.MEAL, amount=42.5, merchant="Cafe Luna"),
        "USD",
        Expense(kind=Kind.TRAVEL, amount=120.0, merchant="Uber"),
        Expense(kind=Kind.LODGING, amount=250.0, merchant="Hotel Zephyr"),
        Expense(kind=Kind.MEAL, amount=18.0, merchant="Corner Deli"),
    ];

    print(try_read("Cafe Luna, lunch, total $42.50"));
    print(currency("Uber ride receipt, total 120.00"));
    print(totals(["Uber ride receipt, total 120.00", "Hotel Zephyr, 2 nights, total $250.00"]));
    print(over_limit(["Corner Deli, sandwich, total $18.00"], 10.0));
}
