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
    Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Customer was charged twice this month."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User wants to update their email address."),
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="Checkout button does not respond on mobile."),
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="App crashes on login for all users."),
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="App crashes on login for all users."),
    Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Customer was charged twice this month."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="User wants to update their email address."),
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="Checkout button does not respond on mobile."),
]);

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    return result.priority == Priority.URGENT or
        (result.priority == Priority.HIGH and result.category == Category.BUG);
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for ticket in tickets {
        result = triage(ticket);
        name = result.category.name;
        if name in counts {
            counts[name] += 1;
        } else {
            counts[name] = 1;
        }
    }
    return counts;
}

with entry {
    tickets = [
        "The app crashes every time I try to log in!",
        "I was charged twice for my subscription this month.",
        "Can you help me update my email address on file?",
        "The checkout button doesn't work on my phone.",
    ];

    for ticket in tickets {
        result = triage(ticket);
        print(f"[{result.priority.name}] [{result.category.name}] {result.summary}");
    }

    print(f"Needs escalation (first ticket): {needs_escalation(tickets[0])}");
    print(f"Counts by category: {count_by_category(tickets)}");
}
