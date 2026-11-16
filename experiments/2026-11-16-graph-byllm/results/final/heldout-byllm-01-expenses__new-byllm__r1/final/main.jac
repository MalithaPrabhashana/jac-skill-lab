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

with entry:__main__ {
    llm.outputs = [
        Expense(kind=Kind.MEAL, amount=42.5, merchant="Cafe Roma"),
        Expense(kind=Kind.TRAVEL, amount=120.0, merchant="Yellow Cab"),
        Expense(kind=Kind.LODGING, amount=250.0, merchant="Grand Hotel"),
        "USD",
    ];
    print(totals(["lunch at Cafe Roma, $42.50", "taxi ride, $120.00"]));
    print(over_limit(["hotel stay, $250.00"], 100.0));
    print(currency("lunch at Cafe Roma, $42.50"));
}
