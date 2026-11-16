import from jaclang.byllm.lib { MockLLM }

enum Priority { LOW, MEDIUM, HIGH, URGENT }
enum Category { BILLING, BUG, ACCOUNT, OTHER }

obj Triage {
    has priority: Priority;
    has category: Category;
    has summary: str;
}
sem Triage.summary = "One sentence, under 20 words.";

glob llm = MockLLM(outputs=[]);

def triage(ticket: str) -> Triage by llm();
sem triage = "Triage a customer support ticket.";
sem triage.ticket = "The ticket text.";

def needs_escalation(ticket: str) -> bool {
    result = triage(ticket);
    return result.priority == Priority.URGENT or
        (result.priority == Priority.HIGH and result.category == Category.BUG);
}

def count_by_category(tickets: list[str]) -> dict[str, int] {
    counts: dict[str, int] = {};
    for t in tickets {
        cat = triage(t).category.name;
        if cat in counts {
            counts[cat] += 1;
        } else {
            counts[cat] = 1;
        }
    }
    return counts;
}

with entry:__main__ {
    llm.outputs = [
        Triage(priority=Priority.HIGH, category=Category.BUG, summary="App crashes when user uploads large files."),
        Triage(priority=Priority.URGENT, category=Category.BILLING, summary="Customer was charged twice for a subscription."),
        Triage(priority=Priority.HIGH, category=Category.BUG, summary="Login page returns a 500 error for all users."),
        Triage(priority=Priority.LOW, category=Category.OTHER, summary="User is asking about the product roadmap."),
        Triage(priority=Priority.MEDIUM, category=Category.BILLING, summary="Invoice amount looks incorrect this month.")
    ];

    ticket1 = "My app keeps crashing every time I upload a large file.";
    result1 = triage(ticket1);
    print(f"Priority: {result1.priority}, Category: {result1.category}, Summary: {result1.summary}");

    ticket2 = "I was charged twice for my subscription this month, please fix urgently!";
    print(f"Needs escalation: {needs_escalation(ticket2)}");

    tickets = [
        "App crashes on file upload.",
        "Login returns 500 error.",
        "My invoice looks wrong this month."
    ];
    print(count_by_category(tickets));
}
