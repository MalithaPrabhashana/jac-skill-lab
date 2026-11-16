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
    Triage(priority=Priority.URGENT, category=Category.BUG, summary="Production outage blocking all customer logins."),
    Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Customer was double charged for last month's invoice."),
    Triage(priority=Priority.LOW, category=Category.ACCOUNT, summary="Customer wants to update their email address on file."),
    Triage(priority=Priority.HIGH, category=Category.BUG, summary="App crashes whenever the user opens the settings page."),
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
        "The site is down for everyone, nobody can log in!",
        "I was charged twice for my subscription this month.",
        "App keeps crashing when I open settings.",
    ];

    print(needs_escalation(tickets[0]));
    print(count_by_category(tickets));
}
