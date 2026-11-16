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
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="Login is broken for all users."),
    Triage(priority=Priority.HIGH, category=Category.BILLING, summary="Customer was double charged this month."),
    Triage(priority=Priority.LOW, category=Category.OTHER, summary="User asking about a feature request."),
]);

sem Triage.priority = "How urgent the ticket is.";
sem Triage.category = "What the ticket is about.";
sem Triage.summary = "One sentence, under 20 words.";

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";
sem triage.ticket = "The raw text of the customer support ticket.";

def needs_escalation(ticket: str) -> bool {
    result: Triage = triage(ticket);
    if (result.priority == Priority.URGENT) {
        return True;
    }
    if (result.priority == Priority.HIGH and result.category == Category.BUG) {
        return True;
    }
    return False;
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for ticket in tickets {
        result: Triage = triage(ticket);
        name: str = result.category.name;
        if (name in counts) {
            counts[name] = counts[name] + 1;
        } else {
            counts[name] = 1;
        }
    }
    return counts;
}

with entry {
    ticket: str = "I was charged twice for my subscription this month.";
    result: Triage = triage(ticket);
    print(result);
    print(needs_escalation(ticket));
}
