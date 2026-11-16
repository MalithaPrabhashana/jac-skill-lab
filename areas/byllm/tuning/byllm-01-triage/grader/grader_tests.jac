import main;
import from jaclang.byllm.lib { MockLLM }
import from main { Triage, Priority, Category, triage, needs_escalation, count_by_category }

def mock(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    main.llm = m;
    return m;
}

test "triage returns the model's Triage" {
    m = mock([Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="Wants a new email.")]);
    t = triage("please change my email");
    assert t.priority == Priority.LOW and t.category == Category.ACCOUNT;
    assert m.exhausted();
}

test "the ticket text reaches the model" {
    m = mock([Triage(priority=Priority.LOW, category=Category.OTHER, summary="x")]);
    triage("zebra-unique-ticket-text");
    assert "zebra-unique-ticket-text" in str(m.seen[0]);
}

test "the function description is sent to the model" {
    m = mock([Triage(priority=Priority.LOW, category=Category.OTHER, summary="x")]);
    triage("hello");
    assert "Triage a customer support ticket" in str(m.seen[0]);
}

test "the summary field description is sent to the model" {
    m = mock([Triage(priority=Priority.LOW, category=Category.OTHER, summary="x")]);
    triage("hello");
    assert "under 20 words" in str(m.seen[0]);
}

test "urgent escalates" {
    mock([Triage(priority=Priority.URGENT, category=Category.BILLING, summary="x")]);
    assert needs_escalation("t") == True;
}

test "high bug escalates, high billing does not" {
    mock([Triage(priority=Priority.HIGH, category=Category.BUG, summary="x")]);
    assert needs_escalation("t") == True;
    mock([Triage(priority=Priority.HIGH, category=Category.BILLING, summary="x")]);
    assert needs_escalation("t") == False;
}

test "escalation calls the model once" {
    m = mock([Triage(priority=Priority.LOW, category=Category.BUG, summary="x")]);
    assert needs_escalation("t") == False;
    assert len(m.seen) == 1;
}

test "count by category" {
    m = mock([
        Triage(priority=Priority.LOW, category=Category.BUG, summary="a"),
        Triage(priority=Priority.LOW, category=Category.BILLING, summary="b"),
        Triage(priority=Priority.HIGH, category=Category.BUG, summary="c")
    ]);
    assert count_by_category(["a", "b", "c"]) == {"BUG": 2, "BILLING": 1};
    assert m.exhausted();
}

test "count of nothing is empty" {
    mock([]);
    assert count_by_category([]) == {};
}
