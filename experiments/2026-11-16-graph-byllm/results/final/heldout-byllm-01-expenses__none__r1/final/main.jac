import from jaclang.byllm.lib { MockLLM }
import from jaclang.byllm.exceptions { OutputConversionError }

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

glob llm = MockLLM(outputs=[
    Expense(kind=Kind.MEAL, amount=12.5, merchant="Cafe Luna"),
    Expense(kind=Kind.MEAL, amount=12.5, merchant="Cafe Luna"),
    Expense(kind=Kind.TRAVEL, amount=45.0, merchant="City Cabs"),
    Expense(kind=Kind.LODGING, amount=250.0, merchant="Grand Hotel"),
    Expense(kind=Kind.MEAL, amount=9.0, merchant="Deli Shop"),
    "USD",
]);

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
    for text in receipts {
        expense = try_read(text);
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
    for text in receipts {
        expense = read_receipt(text);
        if expense.amount > limit {
            merchants.append(expense.merchant);
        }
    }
    return merchants;
}

with entry {
    print(try_read("Cafe Luna receipt: $12.50 total"));
    print(totals(["Cafe Luna receipt: $12.50 total", "City Cabs fare: $45.00"]));
    print(over_limit(["Grand Hotel folio: $250.00", "Deli Shop receipt: $9.00"], 20.0));
    print(currency("Cafe Luna receipt: $12.50 total, paid in USD"));
}
