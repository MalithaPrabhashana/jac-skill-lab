import from jaclang.byllm.lib { MockLLM }

enum Priority {
    LOW,
    MEDIUM,
    HIGH,
    URGENT
}

enum Category {
    BILLING,
    BUG,
    ACCOUNT,
    OTHER
}

obj Triage {
    has priority: Priority;
    has category: Category;
    has summary: str;
}

glob llm = MockLLM(outputs=[
    Triage(priority=Priority.URGENT, category=Category.BILLING, summary="Customer was double charged and wants an immediate refund."),
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="App crashes on login after the latest update."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User wants to change their email address."),
    Triage(priority=Priority.MEDIUM, category=Category.OTHER, summary="General question about product features."),
    Triage(priority=Priority.URGENT, category=Category.BILLING, summary="Customer was double charged and wants an immediate refund."),
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="App crashes on login after the latest update."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User wants to change their email address."),
]);

sem triage = "Triage a customer support ticket.";
sem Triage.summary = "One sentence, under 20 words.";

def triage(ticket: str) -> Triage by llm();

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    return result.priority == Priority.URGENT or
        (result.priority == Priority.HIGH and result.category == Category.BUG);
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for ticket in tickets {
        result = triage(ticket);
        key = result.category.name;
        if key in counts {
            counts[key] += 1;
        } else {
            counts[key] = 1;
        }
    }
    return counts;
}

with entry {
    print(triage("I was charged twice for my subscription this month."));
    print(needs_escalation("The app keeps crashing every time I open it."));
    print(count_by_category([
        "I was charged twice for my subscription this month.",
        "The app keeps crashing every time I open it.",
        "How do I update my email address?",
    ]));
}
