import from jaclang.byllm.lib { MockLLM, OutputConversionError }

glob llm = MockLLM(outputs=[]);

enum Kind { MEAL, TRAVEL, LODGING, OTHER }

obj Expense {
    has kind: Kind;
    has amount: float;
    has merchant: str;
}
sem Expense.amount = "Total paid, in US dollars.";
sem Expense.merchant = "Name of the business that issued the receipt.";

def read_receipt(text: str) -> Expense by llm();
sem read_receipt = "Read one receipt and extract the expense.";
sem read_receipt.text = "The receipt text.";

def currency(text: str) -> str | None by llm();
sem currency = "The ISO 4217 code of the currency the receipt was paid in, or None if the receipt does not say.";

def try_read(text: str) -> Expense | None {
    try {
        return read_receipt(text);
    } except OutputConversionError {
        return None;
    }
}

def totals(receipts: list[str]) -> dict[str, float] {
    out: dict[str, float] = {};
    for r in receipts {
        e = try_read(r);
        if e is None {
            continue;
        }
        out[e.kind.name] = out.get(e.kind.name, 0.0) + e.amount;
    }
    return out;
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
    llm.outputs = [Expense(kind=Kind.MEAL, amount=18.4, merchant="Cafe Rio")];
    print(read_receipt("Cafe Rio, lunch, total $18.40"));
}
