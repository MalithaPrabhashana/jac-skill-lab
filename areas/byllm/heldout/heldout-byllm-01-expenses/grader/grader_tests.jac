import main;
import from jaclang.byllm.lib { MockLLM }
import from main { Kind, Expense, read_receipt, currency, try_read, totals, over_limit }

def mock(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    main.llm = m;
    return m;
}

test "read_receipt returns the model's expense and sends the text" {
    m = mock([Expense(kind=Kind.LODGING, amount=210.0, merchant="Hotel Nord")]);
    e = read_receipt("quokka-receipt-7731");
    assert e.kind == Kind.LODGING and e.amount == 210.0 and e.merchant == "Hotel Nord";
    assert "quokka-receipt-7731" in str(m.seen[0]);
}

test "function and amount descriptions reach the model" {
    m = mock([Expense(kind=Kind.OTHER, amount=1.0, merchant="x")]);
    read_receipt("r");
    sent = str(m.seen[0]);
    assert "Read one receipt and extract the expense" in sent;
    assert "in US dollars" in sent;
}

test "currency can be missing" {
    mock([None, "JPY"]);
    assert currency("no currency here") is None;
    assert currency("paid in yen") == "JPY";
}

test "try_read gives None for an unconvertible answer" {
    mock(["sorry, I cannot read that"] * 10);
    assert try_read("smudged") is None;
}

test "try_read does not hide other errors" {
    mock([]);
    raised = False;
    try {
        try_read("r");
    } except Exception as e {
        raised = True;
    }
    assert raised;
}

test "totals sums per kind with one call per receipt" {
    m = mock([
        Expense(kind=Kind.MEAL, amount=12.5, merchant="a"),
        Expense(kind=Kind.TRAVEL, amount=100.0, merchant="b"),
        Expense(kind=Kind.MEAL, amount=30.0, merchant="c")
    ]);
    assert totals(["1", "2", "3"]) == {"MEAL": 42.5, "TRAVEL": 100.0};
    assert len(m.seen) == 3 and m.exhausted();
}

test "totals of nothing" {
    m = mock([]);
    assert totals([]) == {};
    assert len(m.seen) == 0;
}

test "over_limit keeps order, strictly above, one call each" {
    m = mock([
        Expense(kind=Kind.MEAL, amount=80.0, merchant="Steakhouse"),
        Expense(kind=Kind.TRAVEL, amount=50.0, merchant="Taxi"),
        Expense(kind=Kind.LODGING, amount=300.0, merchant="Inn")
    ]);
    assert over_limit(["a", "b", "c"], 50.0) == ["Steakhouse", "Inn"];
    assert len(m.seen) == 3 and m.exhausted();
}
