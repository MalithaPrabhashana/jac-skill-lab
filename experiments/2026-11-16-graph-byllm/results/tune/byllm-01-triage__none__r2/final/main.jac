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
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="The user cannot log in."),
    Triage(priority=Priority.URGENT, category=Category.BILLING, summary="Duplicate charge needs an urgent refund."),
    Triage(priority=Priority.LOW, category=Category.BUG, summary="Minor cosmetic glitch on the settings page."),
    Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Question about an upcoming invoice."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User wants to update their email address."),
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="Login fails for the user on every attempt.")
]);

sem triage = "Triage a customer support ticket.";
sem Triage.summary = "One sentence, under 20 words.";

def triage(ticket: str) -> Triage by llm();

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    return result.priority == Priority.URGENT or (result.priority == Priority.HIGH and result.category == Category.BUG);
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for t in tickets {
        result = triage(t);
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
    print(triage("I was charged twice for my subscription."));
    print(needs_escalation("The app crashes every time I open it."));
    print(count_by_category([
        "Duplicate charge on my card.",
        "App crashes on login.",
        "I can't reset my password.",
        "What's my next billing date?"
    ]));
}
