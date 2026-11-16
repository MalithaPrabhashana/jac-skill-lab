import from jaclang.byllm.lib { MockLLM }

enum Priority { LOW, MEDIUM, HIGH, URGENT }
enum Category { BILLING, BUG, ACCOUNT, OTHER }

obj Triage {
    has priority: Priority;
    has category: Category;
    has summary: str;
}

glob llm = MockLLM(outputs=[
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="App crashes on login for every user on the latest release."),
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="App crashes on login for every user on the latest release."),
    Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Customer was charged twice for the same invoice."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User wants to change the email on their account.")
]);

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";
sem triage.ticket = "The raw text of the customer support ticket.";
sem Triage.priority = "How urgent the ticket is.";
sem Triage.category = "What the ticket is about.";
sem Triage.summary = "One sentence, under 20 words.";

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    return result.priority == Priority.URGENT or (
        result.priority == Priority.HIGH and result.category == Category.BUG
    );
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for t in tickets {
        result = triage(t);
        name = result.category.name;
        counts[name] = counts.get(name, 0) + 1;
    }
    return counts;
}

with entry {
    print(needs_escalation("The app crashes every time I try to log in."));
    print(count_by_category([
        "App crashes every time I try to log in.",
        "I was charged twice for my subscription this month.",
        "Please update my email on file."
    ]));
}
