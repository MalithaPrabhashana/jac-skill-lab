import from jaclang.byllm.lib { MockLLM }

enum Priority { LOW, MEDIUM, HIGH, URGENT }
enum Category { BILLING, BUG, ACCOUNT, OTHER }

obj Triage {
    has priority: Priority;
    has category: Category;
    has summary: str;
}
sem Triage.summary = "One sentence, under 20 words.";

glob llm = MockLLM(outputs=[
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="App crashes on login for all users."),
    Triage(priority=Priority.HIGH, category=Category.BILLING, summary="Customer was double charged this month."),
    Triage(priority=Priority.MEDIUM, category=Category.ACCOUNT, summary="User cannot reset their password."),
    Triage(priority=Priority.LOW, category=Category.OTHER, summary="User asking about upcoming feature plans."),
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="Checkout page throws an error for some carts."),
]);

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    return result.priority == Priority.URGENT or (result.priority == Priority.HIGH and result.category == Category.BUG);
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for ticket in tickets {
        result = triage(ticket);
        name: str = result.category.name;
        counts[name] = counts.get(name, 0) + 1;
    }
    return counts;
}

with entry:__main__ {
    print(triage("The app keeps crashing every time I try to log in."));
    print(needs_escalation("I was charged twice for my subscription this month."));
    print(count_by_category([
        "I can't log into my account anymore.",
        "There's a bug in the checkout flow.",
        "What features are planned for next release?",
    ]));
}
